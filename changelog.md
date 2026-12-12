# Changelog
All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.2.0] - 2026-12-12
### Added
- Artwork for shows and episodes: a frame from the video or a picture next to
    it, and `cover.jpg` in a show's folder

### Fixed
- Run the Docker image in the `production` environment

## [0.1.0] - 2026-11-29
### Added
- Serve each folder of videos as a podcast feed for Apple Podcasts
- Extract the audio of new videos to `.m4a` in the background, copying AAC
    audio and encoding other codecs to AAC
- Index page with a link to subscribe to each show
- Docker image for `linux/amd64` and `linux/arm64`, published to the GitHub
    Container Registry

[Unreleased]: https://github.com/jacob-carlborg/earshot/compare/v0.2.0...HEAD

[0.2.0]: https://github.com/jacob-carlborg/earshot/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/jacob-carlborg/earshot/releases/tag/v0.1.0
