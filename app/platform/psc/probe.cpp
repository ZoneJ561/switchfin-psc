#include <SDL2/SDL.h>
#include <GLES2/gl2.h>
#include <cstdio>

int main(int, char**) {
    if (SDL_Init(SDL_INIT_VIDEO | SDL_INIT_GAMECONTROLLER) != 0) {
        std::fprintf(stderr, "PSC probe: SDL_Init: %s\n", SDL_GetError());
        return 1;
    }
    SDL_GL_SetAttribute(SDL_GL_CONTEXT_PROFILE_MASK, SDL_GL_CONTEXT_PROFILE_ES);
    SDL_GL_SetAttribute(SDL_GL_CONTEXT_MAJOR_VERSION, 2);
    SDL_GL_SetAttribute(SDL_GL_CONTEXT_MINOR_VERSION, 0);
    SDL_Window* window = SDL_CreateWindow("Switchfin PSC probe", 0, 0, 1280, 720,
                                         SDL_WINDOW_OPENGL | SDL_WINDOW_FULLSCREEN);
    if (!window) {
        std::fprintf(stderr, "PSC probe: SDL_CreateWindow: %s\n", SDL_GetError());
        SDL_Quit();
        return 2;
    }
    SDL_GLContext context = SDL_GL_CreateContext(window);
    if (!context) {
        std::fprintf(stderr, "PSC probe: SDL_GL_CreateContext: %s\n", SDL_GetError());
        SDL_DestroyWindow(window);
        SDL_Quit();
        return 3;
    }
    std::fprintf(stderr, "PSC probe: GL_VENDOR=%s GL_RENDERER=%s GL_VERSION=%s\n",
                 glGetString(GL_VENDOR), glGetString(GL_RENDERER), glGetString(GL_VERSION));
    SDL_GameController* pad = nullptr;
    for (int i = 0; i < SDL_NumJoysticks(); ++i) {
        if (SDL_IsGameController(i)) { pad = SDL_GameControllerOpen(i); break; }
    }
    std::fprintf(stderr, "PSC probe: controller=%s\n", pad ? SDL_GameControllerName(pad) : "none");
    bool running = true;
    Uint32 start = SDL_GetTicks();
    while (running && SDL_GetTicks() - start < 30000) {
        SDL_Event event;
        while (SDL_PollEvent(&event)) {
            if (event.type == SDL_QUIT) running = false;
            if (event.type == SDL_CONTROLLERBUTTONDOWN) {
                std::fprintf(stderr, "PSC probe: button=%u\n", event.cbutton.button);
                if (event.cbutton.button == SDL_CONTROLLER_BUTTON_B) running = false;
            }
        }
        glViewport(0, 0, 1280, 720);
        glClearColor(0.05f, 0.15f, 0.35f, 1.0f);
        glClear(GL_COLOR_BUFFER_BIT);
        SDL_GL_SwapWindow(window);
        SDL_Delay(16);
    }
    if (pad) SDL_GameControllerClose(pad);
    SDL_GL_DeleteContext(context);
    SDL_DestroyWindow(window);
    SDL_Quit();
    return 0;
}
