BUILD_DIR = .build/release
BUNDLE_DIR = build/Mac-In-Mac.app

CONFIG_DEST = $(HOME)/Mac-In-Mac/config.json

.PHONY: build sign-install-tool sign-app bundle run-install run-app deploy-config clean

build:
	swift build -c release

sign-install-tool: build
	codesign --force --sign - --entitlements Resources/InstallationTool.entitlements $(BUILD_DIR)/InstallationTool

sign-app: build
	codesign --force --sign - --entitlements Resources/MacOSVirtualMachineApp.entitlements $(BUILD_DIR)/MacOSVirtualMachineApp

bundle: sign-app
	rm -rf $(BUNDLE_DIR)
	mkdir -p $(BUNDLE_DIR)/Contents/MacOS
	mkdir -p $(BUNDLE_DIR)/Contents/Resources
	cp Resources/Info.plist $(BUNDLE_DIR)/Contents/
	cp $(BUILD_DIR)/MacOSVirtualMachineApp $(BUNDLE_DIR)/Contents/MacOS/
	@if [ -f Resources/AppIcon.icns ]; then cp Resources/AppIcon.icns $(BUNDLE_DIR)/Contents/Resources/; fi
	codesign --force --sign - --entitlements Resources/MacOSVirtualMachineApp.entitlements $(BUNDLE_DIR)

deploy-config:
	@mkdir -p $(HOME)/Mac-In-Mac
	@if [ ! -f $(CONFIG_DEST) ]; then \
		cp config.json $(CONFIG_DEST); \
		echo "Copied config.json to $(CONFIG_DEST)"; \
	fi

run-install: sign-install-tool deploy-config
	$(BUILD_DIR)/InstallationTool

run-app: bundle deploy-config
	open $(BUNDLE_DIR)

clean:
	swift package clean
	rm -rf build
