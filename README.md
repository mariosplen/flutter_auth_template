# flutter_auth_template

A Flutter starter with email and password authentication against
[Supabase](https://supabase.com), using its REST API directly with Dio and
Retrofit instead of the Supabase SDK. It comes with sign up, sign in, sign out
and automatic session refresh, plus a posts tab and a profile tab as examples
of authenticated requests, and a settings tab for the theme and signing out.

It is the starting point for new apps, with authentication, session refresh,
networking, error handling, localization and dependency injection already set
up.

## Setup

The code uses primary constructors and dot shorthands, so it needs Dart 3.13.5
or later.

1. Run [`supabase.sql`](supabase.sql) once in the Supabase SQL Editor.
2. Copy `env/example.json` to `env/dev.json` and fill in your project URL and
   publishable key.
3. Generate the code, which is not committed:

   ```sh
   flutter pub get
   dart run build_runner build
   ```

4. Run the app:

   ```sh
   flutter run --flavor dev --dart-define-from-file=env/dev.json
   ```

## Environments

| | Flavor | Values | Data |
| --- | --- | --- | --- |
| dev-mock | `dev` | `USE_MOCKS=true` | mock data, no Supabase project needed |
| dev | `dev` | `env/dev.json` | your development project |
| prod | `prod` | `env/prod.json` | your live project |

Each one is a launch configuration in VS Code, next to `tests` and
`build_runner`, which generates the code. From the terminal:

```sh
flutter run --flavor dev --dart-define=USE_MOCKS=true
flutter build appbundle --flavor prod --dart-define-from-file=env/prod.json
```

With mock data, any email and password sign in, except the password `wrong`.

The dev flavor has its own app ID, so it can be installed next to prod. The IDs
and names are in `flavorizr.yaml`, which explains how to change them.

Supabase asks new users to confirm their email by default. To skip that while
developing, turn off **Confirm email** in the Email provider settings.

## Permissions

Device permissions use
[permission_handler](https://pub.dev/packages/permission_handler) directly. Ask
right before using the feature:

```dart
final status = await Permission.camera.request();
if (status.isPermanentlyDenied) await openAppSettings();
```

Each permission also needs an entry in `AndroidManifest.xml` and `Info.plist`.
Camera and location are there as examples, so remove the ones your app doesn't
use, and write your own reasons in `Info.plist`.

## Firebase

Firebase stays off until you have a project:

1. Add the Android and iOS apps to the project in the Firebase console. The dev
   flavor has its own ID, so it's a separate app there.
2. Copy the `FIREBASE_` values from the project settings into `env/dev.json`
   and `env/prod.json`.

`initFirebase` starts it with those values, for every Firebase package.

### Push notifications

For iOS, upload an APNs key in the Firebase console and add the **Push
Notifications** capability in Xcode. `google-services.json` and
`GoogleService-Info.plist` are not needed.

The app asks for the notification permission after signing in. Once it's
allowed, get the token that notifications are sent to:

```dart
if (await Permission.notification.isGranted) {
  final token = await FirebaseMessaging.instance.getToken();
}
```

## Linting

The lints come from
[very_good_analysis](https://pub.dev/packages/very_good_analysis). Like Very
Good Ventures' own app template, the project turns off
`public_member_api_docs`, which is meant for packages, so only code that needs
explaining has doc comments.

```sh
flutter analyze
dart format lib
```

## Architecture

The app uses
[Clean Architecture](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html),
adapted for this template. It is inspired a lot by Reso Coder's
[Flutter TDD Clean Architecture course](https://resocoder.com/flutter-clean-architecture-tdd/).
Each feature has a data, a domain and a presentation folder, with the
repository interfaces and use cases in the domain. Settings has nothing to
load, so it only has a presentation folder. This is what it does
differently from the course:

- **`Result` instead of `Either`.** Repositories return a small hand-written
  sealed `Result<T>`, as in the
  [Flutter architecture guide](https://docs.flutter.dev/app-architecture/design-patterns/result),
  rather than dartz's `Either<Failure, T>`.
- **Failures only.** There are no separate exception classes. A data source
  throws a `Failure` that carries its `cause`, and the repository returns it.
  Any other error becomes a `GenericFailure`.
- **Cubits with `AsyncValue`.** Each feature has one cubit instead of a bloc
  with events. Its state is a single class holding one `AsyncValue` per
  operation, modelled on Riverpod's, rather than a sealed family of states.
- **Models and Entities** use mappers and do not extend the entity.
- **Use cases only when they add logic.** Signing in, for example, also saves the
  session. When a use case would only forward the call, the cubit uses the
  repository directly. A use case is a callable class with no `UseCase` base
  class or `Params` object.
- **go_router** with all routes in `app_router.dart`. One redirect sends signed
  out users to the sign-in screen and signed in users to the tabs.
- **Dio and Retrofit** instead of the `http` package.

## Project structure

```text
lib/
  core/
    app/          session, app state, routes and tabs, layered like a feature
    error/        Result, AsyncValue and the base failures
    firebase/     starting Firebase
    l10n/         translations (app_en.arb, app_el.arb) and context.l10n
    logging/      the talker logger, for requests, cubits and your own logs
    network/      the Dio client
    widgets/      the shared LoadingView and FailureView
  features/
    auth/         sign up, sign in, sign out and the token interceptor
    posts/        listing and creating posts
    profile/      the signed-in user's profile
    settings/     theme and sign out
  injection_container.dart   get_it registrations, real and mock
  main.dart
```
