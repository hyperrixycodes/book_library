# Book Library App - Architecture Documentation

## Overview

This Flutter application follows the **MVVM (Model-View-ViewModel)** architecture pattern, which separates concerns into distinct layers for better code organization, testability, and maintainability.

```
┌─────────────────────────────────────────────────────────┐
│                    UI Layer (View)                       │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐ │
│  │   Screens    │  │   Widgets    │  │   Main App   │ │
│  └──────────────┘  └──────────────┘  └──────────────┘ │
└───────────────────────┬─────────────────────────────────┘
                        │
                        ▼
┌─────────────────────────────────────────────────────────┐
│              Business Logic Layer (ViewModel)            │
│  ┌──────────────────────────────────────────────────┐   │
│  │           HomeViewModel (ChangeNotifier)         │   │
│  │  - State Management                               │   │
│  │  - Business Logic                                 │   │
│  │  - UI Updates via notifyListeners()              │   │
│  └──────────────────────────────────────────────────┘   │
└───────────────────────┬─────────────────────────────────┘
                        │
                        ▼
┌─────────────────────────────────────────────────────────┐
│              Data Layer (Repository)                     │
│  ┌──────────────────────────────────────────────────┐   │
│  │           BookRepository                         │   │
│  │  - Data Access                                   │   │
│  │  - Persistence (SharedPreferences)               │   │
│  │  - Data Transformation                           │   │
│  └──────────────────────────────────────────────────┘   │
└───────────────────────┬─────────────────────────────────┘
                        │
                        ▼
┌─────────────────────────────────────────────────────────┐
│              Domain Layer (Model)                        │
│  ┌──────────────────────────────────────────────────┐   │
│  │              Book Model                           │   │
│  │  - Data Structure                                │   │
│  │  - Business Rules                                │   │
│  └──────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────┘
```

---

## Architecture Layers

### 1. **Models** (`lib/models/`)

**Purpose**: Define the data structures and business entities.

**What it contains**:
- `book_model.dart` - Represents a book entity with properties (id, title, author, description, imageUrl, isFavorite)

**Why we need it**:
- **Type Safety**: Ensures data consistency across the app
- **Single Source of Truth**: Defines what a "Book" is
- **Encapsulation**: Groups related data together
- **Immutability**: Can use `copyWith()` for safe updates
- **Validation**: Can include business rules (e.g., required fields)

**Example**:
```dart
class Book {
  final String id;
  final String title;
  final String author;
  // ... other properties
}
```

---

### 2. **Repositories** (`lib/repositories/`)

**Purpose**: Handle data access and persistence. Acts as a bridge between the app and data sources.

**What it contains**:
- `book_repository.dart` - Manages book data operations (CRUD)

**Why we need it**:
- **Abstraction**: Hides data source details (SharedPreferences, API, Database)
- **Single Responsibility**: Only handles data operations
- **Testability**: Easy to mock for testing
- **Flexibility**: Can switch data sources without changing business logic
- **Data Transformation**: Converts between storage format and app format

**Responsibilities**:
- Loading books from storage
- Saving books to storage
- Searching/filtering books
- Managing favorites persistence
- Generating unique IDs

**Example**:
```dart
class BookRepository {
  Future<List<Book>> getBooks() async { ... }
  Future<void> addBook(Book book) async { ... }
  Future<void> deleteBook(String id) async { ... }
}
```

---

### 3. **ViewModels** (`lib/viewmodels/`)

**Purpose**: Contains business logic and manages UI state. Acts as a mediator between View and Model.

**What it contains**:
- `home_viewmodel.dart` - Manages home screen state and logic

**Why we need it**:
- **Separation of Concerns**: UI doesn't contain business logic
- **State Management**: Manages app state using `ChangeNotifier`
- **Reactive Updates**: Notifies UI when state changes via `notifyListeners()`
- **Testability**: Business logic can be tested independently
- **Reusability**: Same ViewModel can be used by multiple Views

**Responsibilities**:
- Loading data from repository
- Processing user actions (search, filter, toggle favorite)
- Managing UI state (loading, error, data)
- Coordinating between repository and UI

**Example**:
```dart
class HomeViewModel extends ChangeNotifier {
  List<Book> _foundBooks = [];
  bool _isLoading = false;
  
  void searchBooks(String query) {
    // Business logic here
    notifyListeners(); // Update UI
  }
}
```

---

### 4. **Screens** (`lib/screens/`)

**Purpose**: UI components that represent full pages/screens of the app.

**What it contains**:
- `home_screen.dart` - Main book list screen
- `book_details_screen.dart` - Book detail view
- `add_book_screen.dart` - Form to add new book
- `edit_book_screen.dart` - Form to edit existing book

**Why we need it**:
- **User Interface**: What users see and interact with
- **Navigation**: Handles screen transitions
- **User Input**: Captures user actions (taps, swipes, form input)
- **Presentation**: Displays data from ViewModel

**Characteristics**:
- **StatelessWidget** or **StatefulWidget**
- Uses `Consumer<HomeViewModel>` to listen to state changes
- Calls ViewModel methods for user actions
- No business logic - only UI concerns

**Example**:
```dart
class HomeScreen extends StatelessWidget {
  Widget build(BuildContext context) {
    return Consumer<HomeViewModel>(
      builder: (context, viewModel, child) {
        // Display data from viewModel
        // Call viewModel methods on user actions
      },
    );
  }
}
```

---

### 5. **Widgets** (`lib/widgets/`)

**Purpose**: Reusable UI components that can be used across multiple screens.

**What it contains**:
- `book_card.dart` - Reusable book card component
- `search_bar_widget.dart` - Search input field
- `empty_state_widget.dart` - Empty state display
- `loading_widget.dart` - Loading indicator
- `favorites_modal.dart` - Favorites modal sheet

**Why we need it**:
- **Reusability**: Write once, use everywhere
- **Consistency**: Same look and feel across app
- **Maintainability**: Update in one place, affects all usages
- **Modularity**: Break complex UI into smaller pieces
- **Single Responsibility**: Each widget has one clear purpose

**Example**:
```dart
class BookCard extends StatelessWidget {
  final Book book;
  // Reusable component for displaying books
}
```

---

## Data Flow

### 1. **Loading Data** (Top to Bottom)
```
User Opens App
    ↓
HomeScreen requests data
    ↓
HomeViewModel.loadBooks()
    ↓
BookRepository.getBooks()
    ↓
SharedPreferences (Storage)
    ↓
Data flows back up
    ↓
ViewModel updates state
    ↓
notifyListeners() triggers UI rebuild
    ↓
HomeScreen displays books
```

### 2. **User Action** (Bottom to Top)
```
User Taps "Add to Favorites"
    ↓
HomeScreen calls viewModel.toggleFavorite(book)
    ↓
HomeViewModel.toggleFavorite()
    ↓
BookRepository.toggleFavorite()
    ↓
SharedPreferences saves change
    ↓
ViewModel updates local state
    ↓
notifyListeners() updates UI
    ↓
Favorite icon changes color
```

---

## Why This Architecture?

### ✅ **Benefits**

1. **Separation of Concerns**
   - Each layer has a single, clear responsibility
   - UI doesn't know about data storage
   - Business logic is isolated

2. **Testability**
   - ViewModels can be tested without UI
   - Repositories can be mocked
   - Models are simple data structures

3. **Maintainability**
   - Easy to find where code belongs
   - Changes in one layer don't break others
   - Clear code organization

4. **Scalability**
   - Easy to add new features
   - Can swap data sources (API instead of SharedPreferences)
   - Can add new screens without changing existing code

5. **Reusability**
   - Widgets can be reused
   - ViewModels can serve multiple screens
   - Models are shared across the app

### 🔄 **MVVM Pattern**

- **Model**: Data structure (Book)
- **View**: UI components (Screens, Widgets)
- **ViewModel**: Business logic and state (HomeViewModel)

**Key Principle**: View knows about ViewModel, ViewModel knows about Model, but Model doesn't know about ViewModel, and ViewModel doesn't know about View.

---

## File Structure

```
lib/
├── main.dart                 # App entry point, theme, routing
├── models/
│   └── book_model.dart       # Book data structure
├── repositories/
│   └── book_repository.dart  # Data access layer
├── viewmodels/
│   └── home_viewmodel.dart   # Business logic & state
├── screens/
│   ├── home_screen.dart      # Main screen
│   ├── book_details_screen.dart
│   ├── add_book_screen.dart
│   └── edit_book_screen.dart
└── widgets/
    ├── book_card.dart
    ├── search_bar_widget.dart
    ├── empty_state_widget.dart
    ├── loading_widget.dart
    └── favorites_modal.dart
```

---

## State Management

**Provider Pattern** is used for state management:

```dart
// In main.dart
MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => HomeViewModel()),
  ],
  child: MaterialApp(...),
)

// In screens
Consumer<HomeViewModel>(
  builder: (context, viewModel, child) {
    // Automatically rebuilds when viewModel.notifyListeners() is called
  },
)
```

**How it works**:
1. ViewModel extends `ChangeNotifier`
2. When state changes, call `notifyListeners()`
3. `Consumer` widgets automatically rebuild
4. UI stays in sync with data

---

## Key Concepts

### **Dependency Flow**
```
Screen → ViewModel → Repository → Model
```

### **Data Flow**
```
Model ← Repository ← ViewModel ← Screen (UI)
```

### **Update Flow**
```
User Action → Screen → ViewModel → Repository → Storage
                                      ↓
                                   State Update
                                      ↓
                              notifyListeners()
                                      ↓
                              UI Rebuilds
```

---

## Best Practices Used

1. **Single Responsibility**: Each class has one job
2. **Dependency Injection**: ViewModel receives Repository
3. **Immutable Models**: Use `copyWith()` for updates
4. **Error Handling**: Try-catch blocks with user feedback
5. **Loading States**: Show loading indicators during async operations
6. **Empty States**: Handle cases when no data exists
7. **Validation**: Form validation before saving
8. **Persistence**: Save important data to SharedPreferences

---

## Summary

This architecture provides:
- **Clear separation** between UI, business logic, and data
- **Easy testing** of business logic without UI
- **Maintainable code** that's easy to understand and modify
- **Scalable structure** that can grow with the app
- **Reusable components** that save development time

The MVVM pattern ensures that each part of the app has a clear purpose and responsibility, making the codebase professional, maintainable, and ready for future enhancements.
