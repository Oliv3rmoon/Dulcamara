/*
 * Dulcamara - Ren'Py 8's core: the SDL3 calls renamed in Ren'Py 8.6's code (sdl3_renames.h), with SDL3's own
 * signatures, and what they do instead (hooks_sdl3.c). Not to include sdl3_renames.h: this file names the core's.
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
#ifndef DR_HOOKS_SDL3_H
#define DR_HOOKS_SDL3_H

#include <SDL3/SDL.h>

/* the controller */
bool dr_Init(SDL_InitFlags flags);
bool dr_InitSubSystem(SDL_InitFlags flags);
bool dr_IsGamepad(SDL_JoystickID instance_id);
SDL_Joystick *dr_OpenJoystick(SDL_JoystickID instance_id);
SDL_Gamepad *dr_OpenGamepad(SDL_JoystickID instance_id);

/* time and waiting */
Uint64 dr_GetTicks(void);
void dr_Delay(Uint32 ms);
SDL_TimerID dr_AddTimer(Uint32 interval, SDL_TimerCallback callback, void *userdata);
bool dr_RemoveTimer(SDL_TimerID id);
bool dr_PollEvent(SDL_Event *event);
bool dr_WaitEvent(SDL_Event *event);
bool dr_WaitEventTimeout(SDL_Event *event, Sint32 timeoutMS);

/* the window and the display */
SDL_Window *dr_CreateWindow(const char *title, int w, int h, SDL_WindowFlags flags);
bool dr_GetWindowSize(SDL_Window *window, int *w, int *h);
bool dr_GetWindowSizeInPixels(SDL_Window *window, int *w, int *h);
bool dr_SetWindowSize(SDL_Window *window, int w, int h);
bool dr_SetWindowFullscreen(SDL_Window *window, bool fullscreen);
SDL_WindowFlags dr_GetWindowFlags(SDL_Window *window);
bool dr_GetDisplayBounds(SDL_DisplayID displayID, SDL_Rect *rect);
bool dr_GetDisplayUsableBounds(SDL_DisplayID displayID, SDL_Rect *rect);
const SDL_DisplayMode *dr_GetCurrentDisplayMode(SDL_DisplayID displayID);
const SDL_DisplayMode *dr_GetDesktopDisplayMode(SDL_DisplayID displayID);

/* OpenGL */
bool dr_GL_LoadLibrary(const char *path);
void dr_GL_UnloadLibrary(void);
SDL_FunctionPointer dr_GL_GetProcAddress(const char *proc);
bool dr_GL_SetAttribute(SDL_GLAttr attr, int value);
bool dr_GL_GetAttribute(SDL_GLAttr attr, int *value);
void dr_GL_ResetAttributes(void);
SDL_GLContext dr_GL_CreateContext(SDL_Window *window);
bool dr_GL_MakeCurrent(SDL_Window *window, SDL_GLContext context);
SDL_Window *dr_GL_GetCurrentWindow(void);
SDL_GLContext dr_GL_GetCurrentContext(void);
bool dr_GL_SetSwapInterval(int interval);
bool dr_GL_GetSwapInterval(int *interval);
bool dr_GL_SwapWindow(SDL_Window *window);
bool dr_GL_DestroyContext(SDL_GLContext context);

/* sound */
SDL_AudioStream *dr_OpenAudioDeviceStream(SDL_AudioDeviceID devid, const SDL_AudioSpec *spec,
                                          SDL_AudioStreamCallback callback, void *userdata);
bool dr_PauseAudioStreamDevice(SDL_AudioStream *stream);
bool dr_ResumeAudioStreamDevice(SDL_AudioStream *stream);
bool dr_LockAudioStream(SDL_AudioStream *stream);
bool dr_UnlockAudioStream(SDL_AudioStream *stream);
bool dr_PutAudioStreamData(SDL_AudioStream *stream, const void *buf, int len);
void dr_DestroyAudioStream(SDL_AudioStream *stream);

#endif
