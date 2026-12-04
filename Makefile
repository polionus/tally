.PHONY: app install run dev snapshot icon clean

app:            ## Build build/Tally.app
	./scripts/build-app.sh

install:        ## Build and copy to /Applications
	./scripts/build-app.sh --install

run: app        ## Build and launch the app bundle
	open build/Tally.app

dev:            ## Quick debug run without bundling
	swift run

snapshot:       ## Render docs/screenshot.png from the real UI
	UNIVERSAL=0 ./scripts/build-app.sh
	./build/Tally.app/Contents/MacOS/Tally --snapshot docs/screenshot.png

icon:           ## Redraw the app icon (needs Pillow)
	python3 scripts/make_icon.py

clean:
	rm -rf .build build
