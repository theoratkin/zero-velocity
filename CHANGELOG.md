# Changelog

[keepachangelog]: http://keepachangelog.com/en/1.0.0/
[semver]: http://semver.org/spec/v2.0.0.html

All notable changes to this project will be documented in this file.

The changelog format is based on [Keep a Changelog][keepachangelog]. \
This project adheres to [Semantic Versioning][semver].

## [Unreleased]

### Added
- Ship can now be precisely rotated with a joystick.
- Data-driven input mappings, which enables custom mappings in the future.


## [2.0.0] - 2020-04-28

### Added
- Asteroids now have health.
- Color feedback for laser heat and asteroids's health.
- AppImage builds.
- An option to toggle FPS display with F2.

### Changed
- Laser's damage is now proportional to its heat.
- Move all HUD to the center of the screen.
- Make the HUD transparent so it doesn't get in the way too much.
- Change heat percentage color to red on overheating.

### Fixed
- Heat being negative sometimes.
- Time counter increases when the game is not active.


## [1.0.0] - 2020-04-16

Game release.

<!--
vim: tw=78 ts=2 sw=2 sts=2 et nonu
-->
