# neo-2048

A classic 2048 game built with **Godot 4**.

## Features

- Fully static-typed GDScript (`class_name` and explicit types).
- Smooth sliding and merging animations (using Tween).
- Dynamic color-coding for tiles up to 2048 and beyond.
- Cross-platform controls: Keyboard (Arrow keys/WASD), Mouse drag, and Touchscreen swipe support.
- Screen size adaptation for mobile and desktop displays.
- Automated GitHub Actions CI/CD for Windows standalone executable exports.

## How to Play

1. Use the **Arrow Keys** / **WASD**, or **Swipe/Drag** (Mouse/Touchscreen) to slide the tiles.
2. Tiles with the same number merge into one when they touch.
3. Add them up to reach **2048**!

## Development

### Prerequisites

- [Godot Engine 4.3](https://godotengine.org/download) or newer.

### Running locally

1. Clone the repository.
2. Open the Godot Editor.
3. Import the project by selecting the `project.godot` file in this repository.
4. Press `F5` to run the game.

## CI/CD and Releases

This project uses **GitHub Actions** to automatically build and package the game whenever a new tag is pushed.

To create a new release:
1. Commit your changes.
2. Tag the commit (e.g., `git tag v1.0.0`).
3. Push the tag (`git push origin v1.0.0`).
4. The Action will build the Windows `.exe` and automatically create a release on GitHub containing the zip file.

## License

This project is licensed under the [BSD 3-Clause License](LICENSE).
