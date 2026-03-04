# Aurora

Single-screen Flutter app that fetches random images from an API, extracts dominant colors with `palette_generator`, and builds an animated gradient background around them. Tap "Another" to get a new image.

## Quick start

```bash
flutter run
```

Flutter 3.9+. No env vars, no config, no extra setup.

## Why these tools

I went with **Cubit** over full Bloc because there's exactly one action — `fetchImage`. Event classes and `mapEventToState` would be ceremony for zero benefit. Sealed state classes with Dart 3 pattern matching give exhaustive checks at compile time, which is the part that actually matters.

**`http`** over Dio for the same reason. One GET call to one endpoint. No interceptors, no retry policies, no multipart uploads. Dio's a great library but it'd be dead weight here.

**No DI framework.** One screen, one cubit, one repository. Constructor injection through `BlocProvider` keeps it testable without Riverpod/GetIt/Injectable overhead. If this grew to 5+ screens I'd reconsider.

## How it works

The cubit calls the repository, which hits `GET /image/` and gets back a JSON blob with a single `url` field pointing to Unsplash. Before passing that URL anywhere, the repository appends `?w=800&q=80&fit=crop`. Unsplash supports the Imgix API, so those parameters are processed server-side — the CDN resizes and recompresses the image before it leaves Unsplash's servers. The phone receives an already-optimised file (~100KB instead of ~5MB) without doing any processing itself.

Palette extraction runs in the cubit, not the widget layer. Palette extraction needs the raw image data, and so does the display widget — naively, that's two network downloads of the same file. Using `CachedNetworkImageProvider` as the source for palette extraction means both operations resolve through the same disk cache. The image is fetched once and cached; the display widget reads from that cache for free. The extractor pulls 16 colors and walks a priority chain (vibrant → lightVibrant → darkVibrant → muted → dominant → first swatch → grey fallback). An `ensureColorful()` extension clamps desaturated or near-black/white colors into a usable range so the gradient always looks intentional.

The two extracted colors (dominant + accent) drive an `AnimatedContainer` gradient background with a 650ms easeInOut transition. The image itself fades in via `AnimatedSwitcher` and scales from 0.95 → 1.0 on arrival.

## The non-obvious bits

**State preservation across loads.** Every state class carries optional `previous*` fields for the image URL, dominant color, and accent color. When a new fetch starts or fails, the old image stays visible and the background holds its color. The UI never flashes to a default grey mid-transition.

**Status bar color.** Updated in a `BlocListener`, not in `build`. `SystemChrome.setSystemUIOverlayStyle` doesn't need to fire on every widget rebuild — only when the palette actually changes.

**Error handling is contextual.** If there's a previous image on screen, errors show as a snackbar — non-disruptive. If it's the first load and there's nothing to show, it's a full-screen error with a retry button. Each exception type (`SocketException`, `TimeoutException`, `HttpException`, `FormatException`) maps to a specific user-facing message.

**404s on the image URL surface immediately.** `CachedNetworkImageProvider` routes load failures through `ImageStreamCompleter.reportError`, which only reaches `ImageStreamListener.onError` callbacks — not through a thrown exception that a normal try/catch sees. `PaletteGenerator.fromImageProvider` registers no `onError` listener, so without intervention a 404 would silently wait out its 15-second internal timeout. The fix: pass an `errorListener` to `CachedNetworkImageProvider` and race `Future.any([_extractPalette(...), errorCompleter.future])`. The moment the image fails, the error completer wins the race and the cubit surfaces the error immediately.

**Haptics.** Light impact feedback on button tap. Small thing but it makes the interaction feel physical.

## Structure

```
lib/
  core/
    constants/
      api_constants.dart
      ui_constants.dart
    theme/
      app_theme.dart
    extensions/
      color_extensions.dart
  features/
    image_viewer/
      data/
        models/
          random_image.dart
        repositories/
          image_repository.dart
      domain/
        image_state.dart
      presentation/
        cubit/
          image_cubit.dart
        screens/
          image_viewer_screen.dart
        widgets/
          image_display.dart
          adaptive_background.dart
          another_button.dart
          loading_indicator.dart
          error_display.dart
  main.dart
```

## Testing

Unit tests cover model JSON parsing (valid, missing key, empty URL), repository behavior (success path, URL optimization, non-200 responses, network/timeout/parse errors), cubit state transitions (initial → loading → loaded, error flows, previous-state preservation, friendly message mapping), and the color extension math (HSL darkening, WCAG contrast selection, ensureColorful clamping). All run with `mocktail` for dependency injection. 23 tests, no mocks of the Flutter framework.

## Checks

```bash
dart format --set-exit-if-changed lib/ test/
flutter analyze
flutter test
```
