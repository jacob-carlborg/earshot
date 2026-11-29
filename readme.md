<p align="center">
  <img src="docs/logo.svg" alt="Earshot logo" width="128" height="128">
</p>

<h1 align="center">Earshot</h1>

<p align="center">Listen to your videos as podcasts, anywhere in the house.</p>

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

## Deploying to a QNAP NAS

1. Build the image (x86-64):

   ```sh
   bin/build-image
   ```

   This writes `dist/earshot-amd64.tar`.

2. In Container Station, open **Images → Import** and import
   `dist/earshot-amd64.tar`.

3. In Container Station, open **Applications → Create** and paste
   [`compose.yaml`](compose.yaml). Change the left side of the `/videos`
   volume, `/share/Multimedia/Podcasts`, to the folder holding your videos
   as seen from the NAS. A shared folder named `Videos` is at
   `/share/Videos`.

4. On the iPhone, open `http://<nas-address>:8765/` in Safari, using the
   NAS's hostname or IP address, and tap a show to add it to Podcasts. If
   tapping doesn't open Podcasts, copy the show's URL and use
   **Library → ⋯ → Follow a Show by URL**. If iOS asks for access to the
   local network, allow it.

To update, rebuild, import the new tarball, and recreate the application.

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
bundle exec rspec
VIDEOS_DIR=/path/to/videos CACHE_DIR=tmp/cache bundle exec puma -C config/puma.rb
```

## License

[MIT](license)
