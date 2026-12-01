/*
 * Dulcamara - Ren'Py 8's core: SDL3's own declarations, renamed as Ren'Py's code sees them (sdl3_renames.h), meet the
 * core's (hooks_sdl3.h). Compiled with -fsyntax-only -Werror by tools/build-renpy.sh and tools/renpy/ps5.sh: a stand-in
 * whose signature is not SDL3's is "conflicting types for 'dr_...'".
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
#include "../../src/core/renpy/sdl3_renames.h"

#include <SDL3/SDL.h>

#include "../../src/core/renpy/hooks_sdl3.h"

int main(void)
{
    return 0;
}
