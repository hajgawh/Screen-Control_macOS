.PHONY: app test preview run release
app:
	./build.sh
run: app
	open build/ScreenControl.app
test: app
	bash Tests/check.sh
preview:
	bash scripts/preview.sh
	cp build/Icon.png Support/AppIcon.png
release:
	bash scripts/release.sh
