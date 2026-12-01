/*
 * Dulcamara - Ren'Py 8's core: forced into every C file of Ren'Py 8.6's (tools/build-renpy.sh compiles them with
 * -include this file). Ren'Py 8.6 uses SDL3; the SDL calls through which it draws, keeps time, waits, plays sound and
 * finds controllers are renamed to the core's own (hooks_sdl3.c). Because the names change before SDL's headers are
 * read, SDL's own declarations are renamed too, so the core's functions keep SDL3's signatures exactly. The rest of
 * SDL is called as it is, and SDL itself is not compiled with this file. Ren'Py 7's (SDL2) is sdl_renames.h.
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
#ifndef DR_SDL3_RENAMES_H
#define DR_SDL3_RENAMES_H

/* the controller: Ren'Py sees only the core's (input.c) */
#define SDL_Init dr_Init
#define SDL_InitSubSystem dr_InitSubSystem
#define SDL_IsGamepad dr_IsGamepad
#define SDL_OpenJoystick dr_OpenJoystick
#define SDL_OpenGamepad dr_OpenGamepad

/* time and waiting: the core's clock (handoff.c) */
#define SDL_GetTicks dr_GetTicks
#define SDL_Delay dr_Delay
#define SDL_AddTimer dr_AddTimer
#define SDL_RemoveTimer dr_RemoveTimer
#define SDL_PollEvent dr_PollEvent
#define SDL_WaitEvent dr_WaitEvent
#define SDL_WaitEventTimeout dr_WaitEventTimeout

/* the window and the display: the picture's size */
#define SDL_CreateWindow dr_CreateWindow
#define SDL_GetWindowSize dr_GetWindowSize
#define SDL_GetWindowSizeInPixels dr_GetWindowSizeInPixels
#define SDL_SetWindowSize dr_SetWindowSize
#define SDL_SetWindowFullscreen dr_SetWindowFullscreen
#define SDL_GetWindowFlags dr_GetWindowFlags
#define SDL_GetDisplayBounds dr_GetDisplayBounds
#define SDL_GetDisplayUsableBounds dr_GetDisplayUsableBounds
#define SDL_GetCurrentDisplayMode dr_GetCurrentDisplayMode
#define SDL_GetDesktopDisplayMode dr_GetDesktopDisplayMode

/* OpenGL: the core's context and framebuffer (gl.c) */
#define SDL_GL_LoadLibrary dr_GL_LoadLibrary
#define SDL_GL_UnloadLibrary dr_GL_UnloadLibrary
#define SDL_GL_GetProcAddress dr_GL_GetProcAddress
#define SDL_GL_SetAttribute dr_GL_SetAttribute
#define SDL_GL_GetAttribute dr_GL_GetAttribute
#define SDL_GL_ResetAttributes dr_GL_ResetAttributes
#define SDL_GL_CreateContext dr_GL_CreateContext
#define SDL_GL_MakeCurrent dr_GL_MakeCurrent
#define SDL_GL_GetCurrentWindow dr_GL_GetCurrentWindow
#define SDL_GL_GetCurrentContext dr_GL_GetCurrentContext
#define SDL_GL_SetSwapInterval dr_GL_SetSwapInterval
#define SDL_GL_GetSwapInterval dr_GL_GetSwapInterval
#define SDL_GL_SwapWindow dr_GL_SwapWindow
#define SDL_GL_DestroyContext dr_GL_DestroyContext

/* sound: the core's mixer (audio.c), through one stand-in audio stream */
#define SDL_OpenAudioDeviceStream dr_OpenAudioDeviceStream
#define SDL_PauseAudioStreamDevice dr_PauseAudioStreamDevice
#define SDL_ResumeAudioStreamDevice dr_ResumeAudioStreamDevice
#define SDL_LockAudioStream dr_LockAudioStream
#define SDL_UnlockAudioStream dr_UnlockAudioStream
#define SDL_PutAudioStreamData dr_PutAudioStreamData
#define SDL_DestroyAudioStream dr_DestroyAudioStream

#endif
