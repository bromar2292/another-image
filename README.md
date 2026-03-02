# Aurora

Single-screen Flutter app that fetches random images from the Aurora API, extracts dominant colors, and creates an immersive adaptive background.

## Run

```bash
flutter run
```

Requires Flutter 3.9+. No additional setup needed.

## Architecture

**Cubit** (`flutter_bloc`) over Bloc — one action (`fetchImage`) doesn't need event classes. Sealed state classes with Dart 3 pattern matching give exhaustive compile-time safety.

**`http`** over Dio — single endpoint, one GET call. No interceptors, no retry logic needed.

**No DI framework** — one screen, one cubit, one repository. Constructor injection via `BlocProvider` is sufficient.

**Repository pattern** abstracts networking. Cubit owns business logic (palette extraction, color selection). Widgets are stateless consumers.

### State flow

```
ImageInitial → ImageLoading → ImageLoaded
                             → ImageError (preserves previous image + colors)
```

Errors with a previous image show a non-disruptive snackbar. First-load errors show a full-screen retry prompt. Background color never flashes to default during transitions.

## Dependencies

| Package | Why |
|---|---|
| `flutter_bloc` | Cubit-based state management with sealed states |
| `http` | Lightweight HTTP client for a single API call |
| `cached_network_image` | Disk-cached image loading with error/placeholder widgets |
| `palette_generator` | Color extraction from images for adaptive backgrounds |

Dev: `bloc_test`, `mocktail`, `flutter_lints`

## Key decisions

- **Palette extraction uses `CachedNetworkImageProvider`** so both color extraction and image display share the same disk cache (single download)
- **Color priority chain**: vibrant > lightVibrant > darkVibrant > muted > dominant > fallback, with `ensureColorful()` clamping desaturated/extreme colors
- **Status bar adapts in `BlocListener`** (not `build`) to avoid unnecessary `SystemChrome` calls on every rebuild
- **Specific exception handling**: `SocketException`, `TimeoutException`, `HttpException`, `FormatException` each map to user-friendly messages

## What I'd add with more time

- Unit tests (model, repository, cubit) and widget tests for screen states
- Preload next image after displaying current for perceived performance
- Integration tests with mock HTTP server
- Offline queue with retry backoff
