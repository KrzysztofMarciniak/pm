# C23 example: a Nuklear menu

A window with **Start**, a **Sound** checkbox, a click counter and **Quit**. Nuklear
comes from Conan; the window and drawing use Xlib (Linux/X11).

## Requirements

A C23 compiler, CMake 3.21+, Conan 2 and, on Debian or Ubuntu:

```sh
sudo apt install build-essential cmake libx11-dev libcmocka-dev doxygen \
  flawfinder valgrind clang clang-format clang-tidy xvfb pipx
pipx install conan
```

## Create the project

```sh
pm -y --name=menu --lang=c --std=c23 --kind=both --build=cmake --test=cmocka menu
cd menu
```

Then create or replace the files below.

## `conanfile.txt`

```ini
# Add dependencies under [requires], e.g. zlib/1.3.1
[requires]
nuklear/4.12.0

[generators]
# used by scripts/tools.sh analyze
AutotoolsDeps
CMakeDeps
CMakeToolchain
```

## `CMakeLists.txt`

Append to the generated file:

```cmake
find_package(nuklear REQUIRED)
find_package(X11 REQUIRED)
target_link_libraries(menu_lib PUBLIC nuklear::nuklear)
target_link_libraries(menu PRIVATE X11::X11)
target_link_libraries(menu_tests PRIVATE nuklear::nuklear)
```

## `include/menu/menu.h`

```c
/** @file menu.h
 *  @brief A small Nuklear menu, independent of the window system.
 */
#ifndef MENU_H
#define MENU_H

#define NK_INCLUDE_FIXED_TYPES
#define NK_INCLUDE_DEFAULT_ALLOCATOR
#define NK_INCLUDE_STANDARD_VARARGS
#include <nuklear.h>

/** What the user has chosen so far. */
typedef struct {
        int clicks;    /**< Times "Start" was pressed. */
        nk_bool sound; /**< State of the "Sound" checkbox. */
        nk_bool quit;  /**< Set when "Quit" is pressed. */
} menu_state;

/** Lay out the menu for one frame.
 *  @param ctx   initialised Nuklear context
 *  @param state menu state, updated in place
 */
void menu_draw(struct nk_context* ctx, menu_state* state);

#endif
```

## `src/menu.c`

```c
#include "menu/menu.h"

void menu_draw(struct nk_context* ctx, menu_state* state) {
        if (nk_begin(ctx, "Menu", nk_rect(0, 0, 320, 240),
                     NK_WINDOW_BORDER | NK_WINDOW_TITLE)) {
                nk_layout_row_dynamic(ctx, 32, 1);
                if (nk_button_label(ctx, "Start")) {
                        state->clicks++;
                }
                nk_checkbox_label(ctx, "Sound", &state->sound);
                nk_labelf(ctx, NK_TEXT_LEFT, "Started %d time(s)",
                          state->clicks);
                if (nk_button_label(ctx, "Quit")) {
                        state->quit = nk_true;
                }
        }
        nk_end(ctx);
}
```

## `src/nuklear_impl.c`

```c
/* The one translation unit that holds the Nuklear implementation. */
#define NK_IMPLEMENTATION
#include "menu/menu.h"
```

## `src/main.c`

```c
/* Minimal Xlib front end: feeds input to Nuklear and draws its commands. */
#include <X11/Xlib.h>
#include <stdio.h>
#include <string.h>

#include "menu/menu.h"

typedef struct {
        Display* dpy;
        Window win;
        GC gc;
        XFontStruct* font;
        Atom wm_delete;
} app;

/* Signature is fixed by Nuklear. */
// NOLINTNEXTLINE(bugprone-easily-swappable-parameters)
static float text_width(nk_handle handle, float height, const char* text,
                        int len) {
        (void)height;
        return (float)XTextWidth(handle.ptr, text, len);
}

static void set_color(const app* a, struct nk_color c) {
        /* Assumes a 24-bit TrueColor display. */
        XSetForeground(a->dpy, a->gc,
                       ((unsigned long)c.r << 16) | ((unsigned long)c.g << 8) |
                           (unsigned long)c.b);
}

static void fill_rect(const app* a, int x, int y, int w, int h,
                      struct nk_color c) {
        set_color(a, c);
        XFillRectangle(a->dpy, a->win, a->gc, x, y, (unsigned)w, (unsigned)h);
}

/* Only the commands this menu produces are handled; corners are square. */
static void render(const app* a, struct nk_context* ctx) {
        const struct nk_command* cmd;

        XClearWindow(a->dpy, a->win);
        nk_foreach(cmd, ctx) {
                switch (cmd->type) {
                        case NK_COMMAND_RECT_FILLED: {
                                const struct nk_command_rect_filled* r =
                                    (const void*)cmd;
                                fill_rect(a, r->x, r->y, r->w, r->h, r->color);
                                break;
                        }
                        case NK_COMMAND_RECT: {
                                const struct nk_command_rect* r =
                                    (const void*)cmd;
                                set_color(a, r->color);
                                XDrawRectangle(a->dpy, a->win, a->gc, r->x,
                                               r->y, r->w, r->h);
                                break;
                        }
                        case NK_COMMAND_TEXT: {
                                const struct nk_command_text* t =
                                    (const void*)cmd;
                                set_color(a, t->foreground);
                                XDrawString(a->dpy, a->win, a->gc, t->x,
                                            t->y + a->font->ascent, t->string,
                                            t->length);
                                break;
                        }
                        default:
                                break;
                }
        }
        XFlush(a->dpy);
}

static void handle_event(const app* a, struct nk_context* ctx, XEvent* ev,
                         menu_state* state) {
        switch (ev->type) {
                case MotionNotify:
                        nk_input_motion(ctx, ev->xmotion.x, ev->xmotion.y);
                        break;
                case ButtonPress:
                case ButtonRelease:
                        if (ev->xbutton.button == Button1) {
                                nk_input_button(ctx, NK_BUTTON_LEFT,
                                                ev->xbutton.x, ev->xbutton.y,
                                                ev->type == ButtonPress);
                        }
                        break;
                case ClientMessage:
                        if ((Atom)ev->xclient.data.l[0] == a->wm_delete) {
                                state->quit = nk_true;
                        }
                        break;
                default:
                        break;
        }
}

static void frame(const app* a, struct nk_context* ctx, menu_state* state) {
        menu_draw(ctx, state);
        render(a, ctx);
        nk_clear(ctx);
}

int main(int argc, char** argv) {
        const int smoke  = argc > 1 && strcmp(argv[1], "--smoke") == 0;
        app a            = {0};
        menu_state state = {0};
        struct nk_context ctx;
        struct nk_user_font font = {0};

        a.dpy = XOpenDisplay(NULL);
        if (a.dpy == NULL) {
                fputs("menu: cannot open display\n", stderr);
                return 1;
        }
        a.font = XLoadQueryFont(a.dpy, "fixed");
        if (a.font == NULL) {
                fputs("menu: cannot load font\n", stderr);
                XCloseDisplay(a.dpy);
                return 1;
        }
        a.win = XCreateSimpleWindow(a.dpy, DefaultRootWindow(a.dpy), 0, 0, 320,
                                    240, 0, 0, 0);
        a.gc  = XCreateGC(a.dpy, a.win, 0, NULL);
        XSetFont(a.dpy, a.gc, a.font->fid);
        XStoreName(a.dpy, a.win, "menu");
        a.wm_delete = XInternAtom(a.dpy, "WM_DELETE_WINDOW", False);
        XSetWMProtocols(a.dpy, a.win, &a.wm_delete, 1);
        XSelectInput(a.dpy, a.win,
                     ExposureMask | ButtonPressMask | ButtonReleaseMask |
                         PointerMotionMask);
        XMapWindow(a.dpy, a.win);

        font.userdata = nk_handle_ptr(a.font);
        font.height   = (float)(a.font->ascent + a.font->descent);
        font.width    = text_width;

        int status = 0;
        if (!nk_init_default(&ctx, &font)) {
                fputs("menu: cannot initialise Nuklear\n", stderr);
                status = 1;
        } else {
                while (!state.quit) {
                        XEvent ev;
                        XNextEvent(a.dpy, &ev);
                        nk_input_begin(&ctx);
                        handle_event(&a, &ctx, &ev, &state);
                        nk_input_end(&ctx);
                        frame(&a, &ctx, &state);
                        /* Second pass so the result of a click is shown at
                         * once. */
                        nk_input_begin(&ctx);
                        nk_input_end(&ctx);
                        frame(&a, &ctx, &state);
                        if (smoke && ev.type == Expose) {
                                break;
                        }
                }
                nk_free(&ctx);
        }

        XFreeGC(a.dpy, a.gc);
        XFreeFont(a.dpy, a.font);
        XDestroyWindow(a.dpy, a.win);
        XCloseDisplay(a.dpy);
        return status;
}
```

## `tests/test_main.c`

```c
// clang-format off
// cmocka needs these four headers first.
#include <setjmp.h>
#include <stdarg.h>
#include <stddef.h>
#include <stdint.h>
#include <cmocka.h>
// clang-format on

#include "menu/menu.h"

static float text_width(nk_handle handle, float height, const char* text,
                        int len) {
        (void)handle;
        (void)height;
        (void)text;
        return (float)len * 6.0F;
}

static void idle_menu_changes_nothing(void** unused) {
        (void)unused;
        struct nk_context ctx;
        struct nk_user_font font = {.height = 13.0F, .width = text_width};
        menu_state state         = {0};

        assert_true(nk_init_default(&ctx, &font));
        menu_draw(&ctx, &state);
        assert_int_equal(state.clicks, 0);
        assert_false(state.quit);
        nk_free(&ctx);
}

int main(void) {
        const struct CMUnitTest tests[] = {
            cmocka_unit_test(idle_menu_changes_nothing)};
        return cmocka_run_group_tests(tests, NULL, NULL);
}
```

## Build and run every script

```sh
scripts/tools.sh deps
scripts/format.sh
cmake -B build -DCMAKE_TOOLCHAIN_FILE=.conan/conan_toolchain.cmake \
  -DCMAKE_BUILD_TYPE=Release
cmake --build build
ctest --test-dir build --output-on-failure
scripts/lint.sh
scripts/tools.sh flawfinder
scripts/tools.sh analyze
scripts/tools.sh valgrind build/menu_tests
xvfb-run -a scripts/tools.sh valgrind build/menu --smoke
scripts/tools.sh docs
build/menu
```

## Clean

```sh
rm -rf build .conan docs/api compile_commands.json
```
