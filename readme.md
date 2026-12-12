<p align="center">
  <img src="docs/logo.svg" alt="Earshot logo" width="128" height="128">
</p>

<h1 align="center">Earshot</h1>

<p align="center">Listen to your videos as podcasts, anywhere in the house.</p>

<p align="center">
  <a href="https://github.com/jacob-carlborg/earshot/actions/workflows/ci.yml"><img src="https://github.com/jacob-carlborg/earshot/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
</p>

Earshot serves the videos in a folder as podcast feeds for Apple Podcasts on the
local network. Each folder becomes a show; videos directly in the top folder
go into a show called "Unsorted".

Every minute the server looks for new videos and copies their audio track
into a small `.m4a` file. AAC audio is copied without re-encoding; any other
codec is encoded to AAC. A video shows up as an episode once its audio is
ready, and Podcasts picks it up the next time it refreshes the show (pull
down on the show to refresh right away).

The video folder is only read. The extracted audio and metadata live in a
separate cache directory; audio for videos that are removed is deleted from
the cache.

Episode titles and dates come from the video's `title` and `DATE` metadata
when present, otherwise from the file name and modification time. Videos
modified in the last two minutes are left alone until they've finished
copying.

### Artwork

Each episode's artwork is a frame from a tenth of the way into the video. To
use a picture instead, put a JPEG or PNG with the same name next to the video,
for example `My Talk.jpg` next to `My Talk.mkv`. A show's artwork is
`cover.jpg` (or `.jpeg` or `.png`, in upper or lower case) in its folder, or
the Earshot logo when there is none; the cover for "Unsorted" goes in the top
folder. Pictures are cropped to a square from the center and scaled to
1400×1400.

Podcasts caches artwork. A replaced picture gets a new URL, so it shows up
once Podcasts refreshes the show, though it may take a while.

## Deploying to a QNAP NAS

1. In Container Station, open **Applications → Create** and paste
   [`compose.yaml`](compose.yaml). Change the left side of the `/videos`
   volume, `/share/Multimedia/Podcasts`, to the folder holding your videos
   as seen from the NAS. A shared folder named `Videos` is at
   `/share/Videos`.

2. On the iPhone, open `http://<nas-address>:8765/` in Safari, using the
   NAS's hostname or IP address, and tap a show to add it to Podcasts. If
   tapping doesn't open Podcasts, copy the show's URL and use
   **Library → ⋯ → Follow a Show by URL**. If iOS asks for access to the
   local network, allow it.

The image, `ghcr.io/jacob-carlborg/earshot`, is published for `linux/amd64`
and `linux/arm64`. To update, recreate the application: it pulls the latest
image every time it's created. Restarting the container isn't enough, since it
keeps running the image it was created from.

### Building the image yourself

To deploy without pulling from the registry, build an x86-64 image tarball:

```sh
bin/build-image
```

This writes `dist/earshot-amd64.tar`. In Container Station, import it with
**Images → Import** before creating the application, and remove the
`pull_policy: always` line from `compose.yaml` so the imported image isn't
replaced by the one from the registry.

## Configuration

| Variable        | Default   | Description                          |
|-----------------|-----------|--------------------------------------|
| `VIDEOS_DIR`    | `/videos` | Folder with the videos (read only)   |
| `CACHE_DIR`     | `/cache`  | Where extracted audio is stored      |
| `PORT`          | `8765`    | HTTP port                            |
| `SCAN_INTERVAL` | `60`      | Seconds between scans for new videos |

## Troubleshooting

The container log lists every video it extracts or skips and every request.

* **`Permission denied` for the videos:** the container runs as user 1000.
  Add `user: "0:0"` to the service in `compose.yaml` to run it as root; the
  video folder stays mounted read-only.
* **A show doesn't update away from home:** expected. The feeds are only
  reachable on the local network. Episodes downloaded at home play anywhere.

## Development

Requires Ruby 4.0 and ffmpeg.

```sh
bundle install
bundle exec rake
VIDEOS_DIR=/path/to/videos CACHE_DIR=tmp/cache bundle exec puma -C config/puma.rb
```

`rake` runs the specs and [Standard]. Run `bundle exec standardrb --fix` to
fix style offenses.

## Contributing

### Changelog

The changelog is maintained in the [changelog.md](changelog.md) file, following
the [Keep a Changelog] format. The changelog is updated incrementally. That is,
for every new feature or bugfix, add an entry to the changelog under the
[Unreleased] section using an appropriate sub header (`Added`, `Changed`,
`Deprecated`, `Removed`, `Fixed`, or `Security`).

Entries under these sub headers determine the semantic version bump when the
next release is cut with [relog].

### GitHub Actions

The actions used by the workflows are locked to verified commits in
[`.github/workflows/actions.lock`](.github/workflows/actions.lock). After adding
a workflow or changing a `uses:` line, regenerate the lockfile with
[gh-actions-lock] and commit it together with the workflow:

```
gh actions-lock
```

### Creating a Release

Releases are cut with [relog], driven by the [Unreleased] section of
`changelog.md`. relog derives the next version from the sub headers under
[Unreleased]:

* `### Fixed` only → patch bump
* `### Added`, `### Changed`, `### Deprecated` → minor bump
* `### Removed` (or "Breaking" anywhere in the section) → major bump

To cut a release, from a clean `master` working tree, run:

```
relog
```

To preview the changes without modifying anything:

```
relog --dry-run
```

To override the auto-detected version:

```
relog X.Y.Z
```

relog rewrites the changelog, commits the result, creates an annotated `vX.Y.Z`
tag, and prompts before pushing. Pushing the `vX.Y.Z` tag triggers the GitHub
Actions workflow defined in
[`.github/workflows/ci.yml`](.github/workflows/ci.yml), which runs the checks,
builds the Docker image, and, in the "Create Release" step, creates a draft
GitHub release using the newly added changelog section as the release notes.
Review the draft release on GitHub and publish it. Publishing the release
triggers [`.github/workflows/publish-image.yml`](.github/workflows/publish-image.yml),
which publishes the Docker image to the GitHub Container Registry as
`ghcr.io/jacob-carlborg/earshot`, tagged `X.Y.Z`, `X.Y`, `X` and `latest`.

[Keep a Changelog]: https://keepachangelog.com/en/1.1.0/
[relog]: https://github.com/jacob-carlborg/relog
[gh-actions-lock]: https://github.com/github/gh-actions-lock
[Standard]: https://github.com/standardrb/standard
[Unreleased]: https://github.com/jacob-carlborg/earshot/blob/master/changelog.md#unreleased

## License

[MIT](license)
