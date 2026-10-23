FLUTTER ?= fvm flutter
DART ?= fvm dart

install:
	$(DART) pub get
	@command -v osv-scanner >/dev/null || brew install osv-scanner

MAIN_CHECKOUT = $(shell git worktree list --porcelain | head -1 | cut -d' ' -f2)

install\:worktree:
	@test -f .env || cp "$(MAIN_CHECKOUT)/.env" .env
	$(DART) pub get
	$(DART) run build_runner build --delete-conflicting-outputs
	$(FLUTTER) gen-l10n

dev:
	$(DART) run build_runner watch --delete-conflicting-outputs

doctor:
	$(FLUTTER) doctor

format:
	$(DART) format lib/ test/

translate:
	$(FLUTTER) gen-l10n

check_translations: translate
	@if [ -f untranslated_messages.json ] && grep -q '"' untranslated_messages.json; then \
		echo "Missing translations detected:"; \
		cat untranslated_messages.json; \
		exit 1; \
	fi

audit:
	osv-scanner scan source --lockfile=pubspec.lock

clean:
	$(FLUTTER) clean

APK_DIR = build/app/outputs/flutter-apk

build_apk:
	$(FLUTTER) build apk && adb install -r $(APK_DIR)/app-release.apk

# One APK per processor family instead of one carrying them all: about a third of
# the size, which is what makes it sendable.
build_apk_share:
	$(FLUTTER) build apk --split-per-abi
	@echo ""
	@echo "À envoyer : $(APK_DIR)/app-arm64-v8a-release.apk"
	@echo "Les autres ne servent qu'aux téléphones anciens (armeabi-v7a) ou aux émulateurs (x86_64)."
	@echo ""
	@ls -lh $(APK_DIR)/*-release.apk

build_icon:
	$(FLUTTER) pub run flutter_launcher_icons:main

build_splash:
	$(FLUTTER) pub run flutter_native_splash:create

# The iOS project is Swift Package Manager only: no Podfile, nothing to pod install.
fix_ios:
	rm -rf ios/.symlinks ios/Flutter/ephemeral
	$(FLUTTER) pub get
	$(FLUTTER) precache --ios

help:
	@echo "Commands:"
	@echo "  install            : Install dependencies (and osv-scanner if missing)"
	@echo "  install:worktree   : Set up a git worktree (.env, dependencies, generated code)"
	@echo "  dev               : Run build_runner in watch mode"
	@echo "  format             : Format Dart files"
	@echo "  audit              : Scan pubspec.lock for known CVEs (needs osv-scanner)"
	@echo "  doctor             : Run flutter doctor"
	@echo "  clean              : Clean flutter project"
	@echo "  build_apk          : Build and install APK"
	@echo "  build_apk_share    : Build one APK per ABI, to send around"
	@echo "  build_icon         : Generate launcher icons"
	@echo "  build_splash       : Generate splash screen"
	@echo "  translate          : Generate l10n files"
	@echo "  check_translations : Generate l10n files + fail if missing translations"
