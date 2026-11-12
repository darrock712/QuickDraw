# QuickDraw (Copycat Canvas)

A pass-and-play drawing game built with Flutter. A player is shown an image for a few seconds, draws it from memory against a timer, then hands the phone to a friend, who tries to pick the original out of four similar images. A correct guess scores a point for the pair.

Built by a team of five as the final project for CSE 340 (Interaction Programming) at the University of Washington, Autumn 2024. This repository was created later from the submitted project, so it has no commit history from the original development.

# Running the app
The game fetches images from the [Unsplash API](https://unsplash.com/documentation). Create a free Unsplash developer app, then pass its access key at build time:

```sh
flutter pub get
flutter run --dart-define=UNSPLASH_ACCESS_KEY=your_access_key
```

# App compatability
- This app is designed mainly as a mobile app but it can also be played on desktop. Simply run flutter run --release to debug (and ensure your device is connected to internet). Note that our app has only been tested on desktops and android devices (So there may be ios permissions that haven't been allowed).

# Project structure
- assets
    - queries.txt: List of all the possible queries/search prompts
    - rules.txt: Rules for our game
    - startScreenBkgd.jpg: image on starting screen
- docs
    - Reflection questions
- lib
    - helpers
        - image_retriever.dart: functions for Unsplash API and to get images for our game
    - models (from Drawing assignment)
        - draw_actions
            - actions folder: different drawing actions (clear, line, null, oval, stroke)
            - draw_actions.dart: DrawAction superclass
        - drawing.dart: drawing class
        - tools.dart: drawing tools
    - providers 
        - drawing_provider.dart: Drawing Provider for drawing related data and actions
        - game_provider.dart: Game Provider for game related data and actions (includes handling images retrieval)
    - screens (UIs that take up whole screen)
        - draw_screen.dart: screen that is displayed after the image screen when user is drawing and up until they have guessed.
        - image_screen.dart: screen that is displayed after the start or results screen when the user is first being shown the image to draw for the current round.
        - results_screen.dart: Displayed after the draw screen and after the user has selected a guess for which image was being drawn.
        - start_screen.dart: Initial screen that is displayed on a new game.
    - views (UIs that take up parts of a screen)
        - draw_area.dart and draw_painter.dart (from Drawing assignment)
        - guessing.dart: Guessing view that displays 4 pictures for the round. Displayed after drawing time is over.
        - rules.dart: Displays the rules (visible from start and results screens)
    - main.dart

# Data Design
- Actions for drawing: We used List<DrawAction>s 
- Image urls: are stored as a Map<String, String> with the first being the url for the imag eand the second being the semantic label from Unsplash. (The map stores data for 4 images)
- Images: are stored as a List<Image> which is created from the image urls Map. It is used for quick access to images returned from the API. (The list stores data for 4 images)
- queries/search inputs to api: are stored as a List<String> and a random one is inputted to Unsplash API every round.

# Data Flow
- Our app uses 2 Providers: GameProvider and DrawingProvider (to cover the two main components)
- Game Provider
    - Handles all the data for each "game".
        - including images (generated every round)
        - queries
        - data to get the correct image/guessed image (reset every round)
        - current score (reset every game)
    - Handles image retrieval (calls `getImages` from `image_retriever.dart`) so the screens can directly call the provider.
    - Handles score changes and guessed image selection.
- Drawing Provider
    - Handles all the data for drawing on the canvas
        - including pending, past, and future actions
        - Selected tool and color
        - And the Drawing
    - Handles creating the drawing and any drawing actions performed (add, undo, redo, clear, startover (for a new round))
    - Also stores and displays the drawing as an image to be used in the results screen.



