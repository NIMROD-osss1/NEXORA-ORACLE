#include <SDL2/SDL.h>
#include <cstdio>

namespace {
constexpr int SCREEN_W = 1920;
constexpr int SCREEN_H = 1080;
constexpr int MENU_COUNT = 4;

void fill(SDL_Renderer* renderer, int x, int y, int w, int h,
          Uint8 red, Uint8 green, Uint8 blue) {
    SDL_Rect rect{x, y, w, h};
    SDL_SetRenderDrawColor(renderer, red, green, blue, 255);
    SDL_RenderFillRect(renderer, &rect);
}
}

int main(int, char**) {
    setvbuf(stdout, nullptr, _IONBF, 0);
    if (SDL_Init(SDL_INIT_VIDEO | SDL_INIT_JOYSTICK | SDL_INIT_GAMECONTROLLER) != 0) {
        std::printf("SDL_Init failed: %s\n", SDL_GetError());
        return 1;
    }

    SDL_Window* window = SDL_CreateWindow(
        "NEXORA ORACLE", SDL_WINDOWPOS_UNDEFINED, SDL_WINDOWPOS_UNDEFINED,
        SCREEN_W, SCREEN_H, 0);
    if (!window) {
        std::printf("SDL_CreateWindow failed: %s\n", SDL_GetError());
        SDL_Quit();
        return 2;
    }

    SDL_Surface* surface = SDL_GetWindowSurface(window);
    SDL_Renderer* renderer = surface ? SDL_CreateSoftwareRenderer(surface) : nullptr;
    if (!renderer) {
        std::printf("SDL renderer failed: %s\n", SDL_GetError());
        SDL_DestroyWindow(window);
        SDL_Quit();
        return 3;
    }

    SDL_Joystick* pad = nullptr;
    if (SDL_NumJoysticks() > 0) pad = SDL_JoystickOpen(0);
    int selected = 0;
    bool running = true;
    SDL_Event event{};

    while (running) {
        while (SDL_PollEvent(&event)) {
            if (event.type == SDL_QUIT) running = false;
            if (event.type == SDL_JOYBUTTONDOWN) {
                if (event.jbutton.button == 0) selected = (selected + 1) % MENU_COUNT;
                if (event.jbutton.button == 1) selected = (selected + MENU_COUNT - 1) % MENU_COUNT;
                if (event.jbutton.button == 6 || event.jbutton.button == 7) running = false;
            }
            if (event.type == SDL_KEYDOWN) {
                if (event.key.keysym.sym == SDLK_RIGHT || event.key.keysym.sym == SDLK_DOWN)
                    selected = (selected + 1) % MENU_COUNT;
                if (event.key.keysym.sym == SDLK_LEFT || event.key.keysym.sym == SDLK_UP)
                    selected = (selected + MENU_COUNT - 1) % MENU_COUNT;
                if (event.key.keysym.sym == SDLK_ESCAPE) running = false;
            }
        }

        SDL_SetRenderDrawColor(renderer, 9, 7, 15, 255);
        SDL_RenderClear(renderer);
        fill(renderer, 0, 0, SCREEN_W, 5, 151, 111, 235);
        fill(renderer, 92, 78, 74, 74, 93, 62, 151);
        fill(renderer, 108, 94, 42, 42, 205, 180, 255);
        fill(renderer, 112, 98, 34, 34, 31, 21, 48);

        fill(renderer, 92, 210, 1736, 300, 20, 15, 31);
        fill(renderer, 92, 210, 8, 300, 151, 111, 235);
        fill(renderer, 145, 270, 760, 3, 88, 64, 137);
        fill(renderer, 145, 330, 560, 3, 88, 64, 137);
        fill(renderer, 145, 390, 690, 3, 88, 64, 137);

        for (int i = 0; i < MENU_COUNT; ++i) {
            const int x = 92 + i * 438;
            const bool active = i == selected;
            fill(renderer, x, 590, 405, 250,
                 active ? 66 : 24, active ? 43 : 18, active ? 103 : 34);
            fill(renderer, x, 590, 405, 5,
                 active ? 190 : 75, active ? 151 : 62, active ? 255 : 98);
            fill(renderer, x + 28, 650, 245, 3, 125, 96, 170);
            fill(renderer, x + 28, 690, 300, 3, 83, 69, 107);
            fill(renderer, x + 28, 730, 210, 3, 83, 69, 107);
        }
        fill(renderer, 92, 930, 1736, 1, 55, 45, 72);
        fill(renderer, 92, 966, 330, 5, 105, 79, 161);

        SDL_RenderPresent(renderer);
        SDL_UpdateWindowSurface(window);
        SDL_Delay(16);
    }

    if (pad) SDL_JoystickClose(pad);
    SDL_DestroyRenderer(renderer);
    SDL_DestroyWindow(window);
    SDL_Quit();
    return 0;
}
