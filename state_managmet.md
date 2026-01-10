## State Management Guidelines for This Project (Cubit)

You should use **Cubit** (from `flutter_bloc`) for state management, while keeping the existing **core / data / domain / presentation** structure.

### 1. Chosen Pattern: Cubit (Bloc Library)

- **App-wide state** (rentals, favorites, user session, settings) is exposed via **Cubit** classes.
- Each Cubit:
  - Has a dedicated **State** class (immutable) describing the UI state.
  - Exposes simple methods like `loadRentals()`, `toggleFavorite()`, `login()`, etc.
- Widgets listen to state via:
  - `BlocBuilder<CubitType, CubitState>()` for rebuilding UI.
  - `BlocListener` / `BlocConsumer` for one-time side effects (snackbars, navigation).
- All cubits are registered once in `MultiBlocProvider` in `main.dart`.

### 2. Where State Lives (Respecting Current Layers)

- **domain/**
  - Pure business logic: `entities/`, `usecases/`, `repositories/` interfaces.
  - No Flutter imports, no Cubit here.
- **data/**
  - Concrete implementations: API/db/local storage (e.g. `database_service.dart`).
  - Cubits can depend on domain usecases and repositories.
- **presentation/**
  - UI layer only: `screens/`, `widgets/`, and thin **cubit-aware** controllers.
  - Screens/widgets must not contain complex business rules; they call Cubit methods.

Recommended place for Cubits:

- Create `lib/presentation/cubits/` and group by feature:
  - `rentals/` → `rental_cubit.dart`, `rental_state.dart`
  - `auth/` → `auth_cubit.dart`, `auth_state.dart`
  - `home/` or `navigation/` → optional UI-only cubits.

### 3. Recommended Cubit Structure

1. **Rental state**
   - Create `RentalCubit` in `presentation/cubits/rentals/rental_cubit.dart`.
   - `RentalState` should include fields like:
     - `List<Rental> rentals`
     - `Set<String> favoriteIds`
     - `Rental? selectedRental`
     - `bool isLoading`, `String? error`
   - Methods:
     - `loadAllRentals()` → calls `GetAllRentalsUseCase` from `domain/usecases`.
     - `toggleFavorite(Rental rental)`.
     - `selectRental(Rental rental)`.

2. **Auth state**
   - Create `AuthCubit` in `presentation/cubits/auth/auth_cubit.dart`.
   - `AuthState` fields:
     - `bool isLoggedIn`
     - `User? user` (or similar model)
     - `bool isLoading`, `String? error`
   - Methods:
     - `login(...)`, `logout()`, `checkAuthStatus()`.

3. **UI/session state** (optional)
   - For bottom navigation, filters, language selection, etc., create small focused cubits under `presentation/cubits/ui/` (e.g. `home_tab_cubit.dart`, `filters_cubit.dart`).

### 4. How Screens Should Use Cubit

- Wrap feature areas with `BlocProvider` or `MultiBlocProvider` (usually from `main.dart` or at screen entry).
- **Home / Rentals screens**
  - Use `BlocBuilder<RentalCubit, RentalState>` to rebuild lists when `rentals` or `favoriteIds` change.
  - Call `context.read<RentalCubit>().toggleFavorite(rental)` from buttons.
  - Trigger loading in `initState` of a `StatefulWidget` wrapper or with a `BlocListener` that fires once.
- **Details / Favorites / My Rentals screens**
  - Receive `Rental` via navigation arguments (already done).
  - For favorite status, read from `state.favoriteIds` in `RentalCubit` instead of local state.
- **Auth screens**
  - Use `BlocBuilder<AuthCubit, AuthState>` for form submit/loading/error.
  - Use `BlocListener<AuthCubit, AuthState>` for navigation on successful login.

### 5. Main Entry (main.dart) Responsibilities

- Keep `main.dart` minimal:
  - Wrap `MaterialApp` with `MultiBlocProvider`:
    - `BlocProvider(create: (_) => RentalCubit(getAllRentalsUseCase))`
    - `BlocProvider(create: (_) => AuthCubit(authRepository))` (when added)
  - Configure theming and `AppRoutes.generateRoute` (already present).
- Do **not** put business logic in `main.dart`; only dependency injection/wiring.

### 6. Implementation Checklist

1. **Add dependencies**
   - In `pubspec.yaml` add:
     - `flutter_bloc`
     - `equatable` (recommended for state equality).
2. **Create Cubit folders and files**
   - `lib/presentation/cubits/rentals/rental_cubit.dart` & `rental_state.dart`.
   - `lib/presentation/cubits/auth/auth_cubit.dart` & `auth_state.dart` (if auth needed).
3. **Wire Cubits in main.dart**
   - Replace or complement existing `MultiProvider` with `MultiBlocProvider`.
   - Inject required usecases/repositories into cubit constructors.
4. **Refactor screens**
   - Remove `ChangeNotifier`/`Provider` usages and direct `setState` where possible.
   - Use `BlocBuilder`, `BlocListener`, and `BlocConsumer` for reactive UI and side effects.
5. **Keep cubits small and focused**
   - Each cubit handles **one** concern (rentals, auth, navigation, filters) to stay testable and maintainable.

Following this guide will let you implement consistent **Cubit-based** state management without breaking the existing clean architecture.

