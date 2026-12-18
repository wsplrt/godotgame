# Countdown

The website in `website/` is plain HTML, CSS and JavaScript. Serve this directory with any static web server, or upload its contents to a static host. All assets and download links are relative.

The `Build Windows game and website` GitHub Actions workflow exports the Godot 4.4.1 project for Windows, places the game ZIP in `website/`, and creates `countdown-website.zip` with the entire website. The workflow commits those files to the same branch. Open `website/index.html` to view the site; extract the website ZIP into the hosting root to deploy it.

The project source archive is `website/countdown-source.zip`. After modifying the game, update it using `zip -qr website/countdown-source.zip game -x 'game/.godot/*'`. See `game/README.md` for controls and source details.
