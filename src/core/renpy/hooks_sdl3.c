/*
 * Dulcamara - Ren'Py 8's core: what Ren'Py 8.6's SDL3 calls do instead (sdl3_renames.h renames them in Ren'Py's code;
 * this file calls the real SDL). Ren'Py draws into the core's OpenGL context (gl.c), keeps the core's time and waits
 * through it (handoff.c), mixes into the core's sound (audio.c) and sees only the core's controller (input.c). SDL
 * still runs underneath, with its dummy video driver and without its audio, for the window object, events and threads.
 * Ren'Py 7's (SDL2) is hooks.c.
 *
 * On a thread other than Ren'Py's (its helpers), SDL_Delay and the waits are SDL's own, in real time.
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
#include "hooks_sdl3.h"

#include "audio.h"
#include "frames.h"
#include "gl.h"
#include "handoff.h"
#include "hooks.h"
#include "input.h"
#include "log.h"

#include <SDL3/SDL.h>
#include <pthread.h>
#include <string.h>

/* ---------------------------------------------------------------- state */

#define TIMERS 64

typedef struct
{
    SDL_TimerID id; /* 0: free */
    int64_t due_usec;
    SDL_TimerCallback callback;
    void *param;
    Uint32 interval;
} Timer;

static pthread_mutex_t timer_lock = PTHREAD_MUTEX_INITIALIZER;
static Timer timers[TIMERS];
static SDL_TimerID next_timer = 1;
static int gl_attributes[64];
static SDL_Window *gl_window;
static int context_token; /* SDL_GLContext is a pointer: the core's one context is this address */
static int window_w = 1280, window_h = 720;
static SDL_WindowID picture_window; /* the window the picture is drawn for (its id: SDL may have destroyed it since) */
static bool quit_given; /* the poll's SDL_EVENT_QUIT for a stop, given once */

void hooks_reset(void)
{
    quit_given = false;
    pthread_mutex_lock(&timer_lock);
    memset(timers, 0, sizeof(timers));
    next_timer = 1;
    pthread_mutex_unlock(&timer_lock);
    memset(gl_attributes, 0, sizeof(gl_attributes));
    gl_window = NULL;
    picture_window = 0;
    window_w = 1280;
    window_h = 720;
}

/* ---------------------------------------------------------------- time */

static void fire_timers(void)
{
    const int64_t now = handoff_now_usec();
    for (int i = 0; i < TIMERS; ++i)
    {
        pthread_mutex_lock(&timer_lock);
        Timer t = timers[i];
        const bool due = t.id && t.due_usec <= now;
        pthread_mutex_unlock(&timer_lock);
        if (!due)
            continue;
        const Uint32 again = t.callback(t.param, t.id, t.interval); /* pygame's: pushes its event */
        pthread_mutex_lock(&timer_lock);
        if (timers[i].id == t.id)
        {
            if (again)
            {
                timers[i].interval = again;
                timers[i].due_usec = now + (int64_t)again * 1000;
            }
            else
                timers[i].id = 0;
        }
        pthread_mutex_unlock(&timer_lock);
    }
}

void hooks_sleep_until(int64_t until_usec)
{
    gl_flush_pending();
    while (handoff_now_usec() < until_usec)
    {
        fire_timers();
        if (!handoff_yield())
            return;
    }
    fire_timers();
}

Uint64 dr_GetTicks(void)
{
    return (Uint64)(handoff_now_usec() / 1000);
}

void dr_Delay(Uint32 ms)
{
    if (!handoff_on_engine_thread())
    {
        SDL_Delay(ms);
        return;
    }
    hooks_sleep_until(handoff_now_usec() + (int64_t)ms * 1000);
}

SDL_TimerID dr_AddTimer(Uint32 interval, SDL_TimerCallback callback, void *userdata)
{
    pthread_mutex_lock(&timer_lock);
    SDL_TimerID id = 0;
    for (int i = 0; i < TIMERS && !id; ++i)
        if (!timers[i].id)
        {
            id = next_timer++;
            timers[i] = (Timer){id, handoff_now_usec() + (int64_t)interval * 1000, callback, userdata, interval};
        }
    pthread_mutex_unlock(&timer_lock);
    if (!id)
        SDL_SetError("Dulcamara: no free timer");
    return id;
}

bool dr_RemoveTimer(SDL_TimerID id)
{
    bool removed = false;
    pthread_mutex_lock(&timer_lock);
    for (int i = 0; i < TIMERS; ++i)
        if (id && timers[i].id == id)
        {
            timers[i].id = 0;
            removed = true;
        }
    pthread_mutex_unlock(&timer_lock);
    return removed;
}

/* The first input events Ren'Py gets, in the log: a console where its controller does nothing says how far a press
 * got (the frontend's buttons are logged by core.c, the controller's making by input.c). */
static void note_event(bool got, const SDL_Event *event)
{
    static int noted;
    if (!got || !event || noted >= 16)
        return;
    const char *what = NULL;
    int detail = 0;
    switch (event->type)
    {
    case SDL_EVENT_GAMEPAD_ADDED:
        what = "a controller added";
        detail = (int)event->gdevice.which;
        break;
    case SDL_EVENT_GAMEPAD_BUTTON_DOWN:
        what = "a controller's button pressed";
        detail = event->gbutton.button;
        break;
    case SDL_EVENT_JOYSTICK_BUTTON_DOWN:
        what = "a joystick's button pressed";
        detail = event->jbutton.button;
        break;
    case SDL_EVENT_KEY_DOWN:
        what = "a key pressed";
        detail = (int)event->key.scancode;
        break;
    case SDL_EVENT_MOUSE_BUTTON_DOWN:
        what = "a mouse button pressed";
        detail = event->button.button;
        break;
    default:
        return;
    }
    ++noted;
    log_queue(1, "renpy: Ren'Py gets %s (%d)%s", what, detail,
              SDL_GetKeyboardFocus() ? "" : "; no window has the keyboard's focus");
}

/* What Ren'Py's thread does each time it looks for events: the timers that are due, the pointer's moves. */
static void before_events(void)
{
    fire_timers();
    input_pump(picture_window ? SDL_GetWindowFromID(picture_window) : NULL, window_w, window_h);
}

/* event may be NULL (pygame's wait() passes NULL; a poll with NULL only says whether one is waiting) */
bool dr_PollEvent(SDL_Event *event)
{
    if (handoff_on_engine_thread())
    {
        before_events();
        if (handoff_stopping() && !quit_given)
        {
            /* the game is being closed: Ren'Py quits (python.c). Once: pygame's get and clear poll until no event
             * is left (its waits answer SDL_EVENT_QUIT each time) */
            quit_given = true;
            if (event)
            {
                memset(event, 0, sizeof(*event));
                event->type = SDL_EVENT_QUIT;
            }
            return true;
        }
    }
    const bool got = SDL_PollEvent(event);
    note_event(got, event);
    return got;
}

bool dr_WaitEventTimeout(SDL_Event *event, Sint32 timeoutMS)
{
    if (!handoff_on_engine_thread())
        return SDL_WaitEventTimeout(event, timeoutMS);
    const int64_t until = timeoutMS < 0 ? INT64_MAX : handoff_now_usec() + (int64_t)timeoutMS * 1000;
    for (;;)
    {
        before_events();
        if (SDL_PollEvent(event))
        {
            note_event(true, event);
            return true;
        }
        if (handoff_now_usec() >= until)
            return false;
        gl_flush_pending();
        if (!handoff_yield())
        {
            /* the game is being closed: Ren'Py is asked to quit (python.c); meanwhile its waits end at once */
            if (event)
            {
                memset(event, 0, sizeof(*event));
                event->type = SDL_EVENT_QUIT;
            }
            return true;
        }
    }
}

bool dr_WaitEvent(SDL_Event *event)
{
    return dr_WaitEventTimeout(event, -1);
}

/* ---------------------------------------------------------------- the controller */

/* The core mixes Ren'Py's sound itself (audio.c): SDL's audio is never started (the PS5's SDL3 is built without it). */
static SDL_InitFlags without_audio(SDL_InitFlags flags)
{
    return flags & ~(SDL_InitFlags)SDL_INIT_AUDIO;
}

bool dr_Init(SDL_InitFlags flags)
{
    log_step("SDL starting (0x%x)", (unsigned)flags);
    const bool r = SDL_Init(without_audio(flags));
    log_step("SDL started (%d)", r ? 0 : -1);
    if (r)
        input_attach(); /* the controller's keys and clicks go into SDL's events once they are up */
    return r;
}

bool dr_InitSubSystem(SDL_InitFlags flags)
{
    log_step("SDL's part starting (0x%x)", (unsigned)flags);
    const bool r = SDL_InitSubSystem(without_audio(flags));
    log_step("SDL's part started (%d)", r ? 0 : -1);
    if (r)
        input_attach();
    return r;
}

bool dr_IsGamepad(SDL_JoystickID instance_id)
{
    return input_is_ours((int)instance_id) ? SDL_IsGamepad(instance_id) : false;
}

SDL_Joystick *dr_OpenJoystick(SDL_JoystickID instance_id)
{
    if (!input_is_ours((int)instance_id))
    {
        SDL_SetError("Dulcamara: Ren'Py uses its own controller");
        return NULL;
    }
    return SDL_OpenJoystick(instance_id);
}

SDL_Gamepad *dr_OpenGamepad(SDL_JoystickID instance_id)
{
    if (!input_is_ours((int)instance_id))
    {
        SDL_SetError("Dulcamara: Ren'Py uses its own controller");
        return NULL;
    }
    SDL_Gamepad *gamepad = SDL_OpenGamepad(instance_id);
    log_queue(gamepad ? 1 : 2, "renpy: Ren'Py opens its controller as a game controller: %s",
              gamepad ? "done" : SDL_GetError());
    return gamepad;
}

/* ---------------------------------------------------------------- the window and the display */

SDL_Window *dr_CreateWindow(const char *title, int w, int h, SDL_WindowFlags flags)
{
    if ((flags & SDL_WINDOW_FULLSCREEN) || w <= 0 || h <= 0)
        w = DR_MAX_W, h = DR_MAX_H;
    frames_fit(w, h, DR_MAX_W, DR_MAX_H, &w, &h);
    flags &= ~(SDL_WindowFlags)(SDL_WINDOW_OPENGL | SDL_WINDOW_FULLSCREEN | SDL_WINDOW_HIGH_PIXEL_DENSITY |
                                SDL_WINDOW_MAXIMIZED);
    SDL_Window *window = SDL_CreateWindow(title, w, h, flags | SDL_WINDOW_HIDDEN);
    if (window)
    {
        picture_window = SDL_GetWindowID(window);
        window_w = w;
        window_h = h;
        log_queue(1, "renpy: the picture is %dx%d", w, h);
    }
    return window;
}

bool dr_GetWindowSize(SDL_Window *window, int *w, int *h)
{
    (void)window;
    if (w)
        *w = window_w;
    if (h)
        *h = window_h;
    return true;
}

/* pygame's get_drawable_size: the picture is drawn at its own size */
bool dr_GetWindowSizeInPixels(SDL_Window *window, int *w, int *h)
{
    return dr_GetWindowSize(window, w, h);
}

bool dr_SetWindowSize(SDL_Window *window, int w, int h)
{
    frames_fit(w, h, DR_MAX_W, DR_MAX_H, &w, &h);
    window_w = w;
    window_h = h;
    SDL_SetWindowSize(window, w, h);
    gl_resize(w, h);
    return true;
}

bool dr_SetWindowFullscreen(SDL_Window *window, bool fullscreen)
{
    if (fullscreen)
        dr_SetWindowSize(window, DR_MAX_W, DR_MAX_H);
    return true;
}

/* Shown, focused and drawn with OpenGL: Ren'Py 8.6 draws a hidden or minimised window at 5 frames a second. */
SDL_WindowFlags dr_GetWindowFlags(SDL_Window *window)
{
    return (SDL_GetWindowFlags(window) | SDL_WINDOW_OPENGL | SDL_WINDOW_INPUT_FOCUS | SDL_WINDOW_MOUSE_FOCUS) &
           ~(SDL_WindowFlags)(SDL_WINDOW_HIDDEN | SDL_WINDOW_MINIMIZED | SDL_WINDOW_OCCLUDED);
}

/* SDL's dummy driver has one display, whose ID SDL_GetDisplays, SDL_GetPrimaryDisplay and SDL_GetDisplayForWindow
 * agree on; whatever the ID, it is as large as any window Ren'Py asks for. */
bool dr_GetDisplayBounds(SDL_DisplayID displayID, SDL_Rect *rect)
{
    (void)displayID;
    *rect = (SDL_Rect){0, 0, DR_DISPLAY_W, DR_DISPLAY_H};
    return true;
}

bool dr_GetDisplayUsableBounds(SDL_DisplayID displayID, SDL_Rect *rect)
{
    return dr_GetDisplayBounds(displayID, rect);
}

const SDL_DisplayMode *dr_GetCurrentDisplayMode(SDL_DisplayID displayID)
{
    static SDL_DisplayMode mode = {0, SDL_PIXELFORMAT_XRGB8888, DR_DISPLAY_W, DR_DISPLAY_H, 1.0f, 60.0f, 60, 1, NULL};
    mode.displayID = displayID;
    return &mode;
}

const SDL_DisplayMode *dr_GetDesktopDisplayMode(SDL_DisplayID displayID)
{
    return dr_GetCurrentDisplayMode(displayID);
}

/* ---------------------------------------------------------------- OpenGL */

bool dr_GL_LoadLibrary(const char *path)
{
    (void)path;
    return true;
}

void dr_GL_UnloadLibrary(void)
{
}

SDL_FunctionPointer dr_GL_GetProcAddress(const char *proc)
{
    void *found = gl_proc(proc);
    SDL_FunctionPointer fn;
    _Static_assert(sizeof(fn) == sizeof(found), "a function pointer is as large as a data pointer");
    memcpy(&fn, &found, sizeof(fn));
    return fn;
}

bool dr_GL_SetAttribute(SDL_GLAttr attr, int value)
{
    if ((int)attr >= 0 && (int)attr < 64)
        gl_attributes[attr] = value;
    return true;
}

bool dr_GL_GetAttribute(SDL_GLAttr attr, int *value)
{
    switch (attr)
    {
    case SDL_GL_RED_SIZE:
    case SDL_GL_GREEN_SIZE:
    case SDL_GL_BLUE_SIZE:
    case SDL_GL_ALPHA_SIZE:
        *value = 8;
        return true;
    case SDL_GL_DOUBLEBUFFER:
        *value = 1;
        return true;
    default:
        *value = (int)attr >= 0 && (int)attr < 64 ? gl_attributes[attr] : 0;
        return true;
    }
}

void dr_GL_ResetAttributes(void)
{
    memset(gl_attributes, 0, sizeof(gl_attributes));
}

SDL_GLContext dr_GL_CreateContext(SDL_Window *window)
{
    char error[256];
    log_step("OpenGL starting, %dx%d", window_w, window_h);
    if (!gl_create(window_w, window_h, gl_attributes[SDL_GL_DEPTH_SIZE], error, sizeof(error)))
    {
        log_queue(2, "renpy: no OpenGL: %s", error);
        SDL_SetError("%s", error);
        return NULL;
    }
    log_queue(1, "renpy: %s", gl_renderer());
    log_step("OpenGL started: %s", gl_renderer());
    gl_window = window;
    return (SDL_GLContext)(void *)&context_token;
}

bool dr_GL_MakeCurrent(SDL_Window *window, SDL_GLContext context)
{
    (void)window;
    return gl_make_current(context != NULL);
}

SDL_Window *dr_GL_GetCurrentWindow(void)
{
    return gl_window;
}

SDL_GLContext dr_GL_GetCurrentContext(void)
{
    return gl_window ? (SDL_GLContext)(void *)&context_token : NULL;
}

bool dr_GL_SetSwapInterval(int interval)
{
    (void)interval;
    return true;
}

bool dr_GL_GetSwapInterval(int *interval)
{
    if (interval)
        *interval = 1;
    return true;
}

bool dr_GL_SwapWindow(SDL_Window *window)
{
    (void)window;
    gl_present();
    if (handoff_on_engine_thread())
        handoff_yield(); /* a frame shown: control goes back to the frontend */
    return true;
}

bool dr_GL_DestroyContext(SDL_GLContext context)
{
    (void)context;
    gl_destroy();
    gl_window = NULL;
    return true;
}

/* ---------------------------------------------------------------- sound */

/* Ren'Py 8.6 opens an audio stream with a callback that mixes and hands its mix over with SDL_PutAudioStreamData.
 * audio.c (unchanged, Ren'Py 7's too) calls a mixer that fills a buffer: mix_through_stream is that mixer. While
 * Ren'Py's callback runs, under audio.c's lock, its SDL_PutAudioStreamData copies into the frontend's buffer. */
static int stream_token; /* SDL_AudioStream is opaque: the core's one stream is this address */
static SDL_AudioStreamCallback stream_callback;
static void *stream_userdata;
static uint8_t *put_into; /* while Ren'Py's callback runs (under audio_lock): the frontend's buffer */
static int put_room, put_done;

static void mix_through_stream(void *unused, uint8_t *stream, int len) /* a dr_mix_fn; audio_render holds the lock */
{
    (void)unused;
    if (!stream_callback)
        return;
    put_into = stream;
    put_room = len;
    put_done = 0;
    stream_callback(stream_userdata, (SDL_AudioStream *)(void *)&stream_token, len, len);
    put_into = NULL;
}

SDL_AudioStream *dr_OpenAudioDeviceStream(SDL_AudioDeviceID devid, const SDL_AudioSpec *spec,
                                          SDL_AudioStreamCallback callback, void *userdata)
{
    (void)devid;
    if (!spec)
    {
        SDL_SetError("Dulcamara: the core's sound needs Ren'Py's format");
        return NULL;
    }
    if (spec->format != SDL_AUDIO_F32 || spec->channels != 2)
        log_queue(2, "renpy: Ren'Py's mixer is not 32-bit float stereo (format 0x%x, %d channels)",
                  (unsigned)spec->format, spec->channels);
    int freq = spec->freq;
    uint8_t channels = (uint8_t)spec->channels;
    audio_lock();
    stream_callback = callback;
    stream_userdata = userdata;
    audio_open(&freq, &channels, mix_through_stream, NULL);
    audio_unlock();
    /* The mixer runs at 48 kHz whatever Ren'Py asked for (a game's config.sound_sample_rate may be 44100), and Ren'Py
     * reads audio_spec.freq right after this (media_init) to resample its sounds to it, as SDL2's SDL_OpenAudio wrote
     * into its desired spec. The object is Ren'Py's own non-const global (renpysound_core.c: audio_spec), so writing
     * through the pointer is defined. */
    if (spec->freq != DR_AUDIO_RATE)
        ((SDL_AudioSpec *)spec)->freq = DR_AUDIO_RATE;
    return (SDL_AudioStream *)(void *)&stream_token;
}

bool dr_PauseAudioStreamDevice(SDL_AudioStream *stream)
{
    (void)stream;
    audio_pause(true);
    return true;
}

bool dr_ResumeAudioStreamDevice(SDL_AudioStream *stream)
{
    (void)stream;
    audio_pause(false);
    return true;
}

bool dr_LockAudioStream(SDL_AudioStream *stream)
{
    (void)stream;
    audio_lock();
    return true;
}

bool dr_UnlockAudioStream(SDL_AudioStream *stream)
{
    (void)stream;
    audio_unlock();
    return true;
}

/* Inside Ren'Py's callback: its mix, into the frontend's buffer (at most the room left). Outside one there is no
 * buffer to put it in: dropped. */
bool dr_PutAudioStreamData(SDL_AudioStream *stream, const void *buf, int len)
{
    (void)stream;
    if (!put_into || !buf || len <= 0)
        return true;
    const int room = put_room - put_done, n = len < room ? len : room;
    if (n > 0)
    {
        memcpy(put_into + put_done, buf, (size_t)n);
        put_done += n;
    }
    return true;
}

void dr_DestroyAudioStream(SDL_AudioStream *stream)
{
    (void)stream;
    audio_lock();
    audio_close();
    stream_callback = NULL;
    stream_userdata = NULL;
    audio_unlock();
}
