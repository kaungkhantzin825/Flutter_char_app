# MyChat - Modern Chat Application

A unique, modern chat application built with Flutter and Riverpod 3.x state management. MyChat features dynamic group UIs that change based on group type, providing specialized experiences for different content categories.

## 🎯 Features

### Core Features
- ✅ Modern, clean UI design (not copying Telegram)
- ✅ Group creation and management
- ✅ Group link sharing
- ✅ QR code sharing for group invites
- ✅ Pin/unpin groups
- ✅ Unread message counters
- ✅ Multiple group types with unique UIs

### Dynamic Group Types

Each group type has its own specialized UI:

#### 🛒 E-commerce Groups
- Product grid layout
- Product cards with images, prices, and ratings
- Shopping-focused chat interface
- Demo products included

#### 🎬 Movies & Series Groups
- Featured movie banner
- Movie cards with ratings and genres
- Streaming-style layout
- Play buttons and movie metadata

#### 💼 Job Listings Groups
- Job board layout
- Job cards with company info, salary, and location
- Apply and details buttons
- Professional UI design

#### 🎥 Video Groups
- Video feed layout
- Thumbnail previews with duration
- Creator information and view counts
- YouTube-style interface

#### 🔴 Live Events Groups
- Live streaming interface
- Real-time viewer count
- Live chat overlay
- Interactive engagement features

#### 💬 General Chat Groups
- Traditional chat bubbles
- Message timestamps
- User avatars
- Clean messaging interface

## 🏗️ Architecture

### State Management
- **Riverpod 3.x** for state management
- `StateNotifierProvider` for groups management
- Reactive UI updates

### Project Structure
```
lib/
├── main.dart                          # App entry point
├── models/
│   ├── chat_group.dart               # Group model
│   ├── message.dart                  # Message model
│   └── group_type.dart               # Group type enum
├── providers/
│   └── groups_provider.dart          # Riverpod state management
├── screens/
│   ├── home_screen.dart              # Main chat list
│   ├── chat_screen.dart              # Dynamic chat view
│   ├── create_group_screen.dart      # Group creation
│   └── group_info_screen.dart        # Group settings & sharing
└── widgets/
    ├── group_list_item.dart          # Chat list item
    └── chat_views/
        ├── ecommerce_view.dart       # E-commerce UI
        ├── movies_view.dart          # Movies UI
        ├── jobs_view.dart            # Jobs UI
        ├── videos_view.dart          # Videos UI
        ├── live_events_view.dart     # Live events UI
        └── general_chat_view.dart    # General chat UI
```

## 🎨 Design System

### Color Palette
- Primary: `#6C5CE7` (Purple)
- Background: `#F8F9FA` (Light Gray)
- Gradients: Dynamic per group type

### Typography
- Material 3 design system
- Custom font weights for hierarchy
- Responsive text sizing

### Components
- Rounded corners (12-24px radius)
- Gradient avatars
- Card-based layouts
- Modern shadows and elevations

## 📦 Dependencies

```yaml
dependencies:
  flutter_riverpod: ^2.6.1      # State management
  riverpod_annotation: ^2.6.1   # Code generation
  qr_flutter: ^4.1.0            # QR code generation
  share_plus: ^10.1.2           # Share functionality
  uuid: ^4.5.1                  # Unique ID generation
  intl: ^0.19.0                 # Date formatting

dev_dependencies:
  build_runner: ^2.4.13         # Code generation
  riverpod_generator: ^2.6.2    # Riverpod codegen
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.9.0 or higher)
- Dart SDK
- Android Studio / VS Code

### Installation

1. Navigate to the project directory:
```bash
cd flutter_application_1
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

## 📱 Demo Data

The app includes pre-populated demo data:

- **6 demo groups** covering all group types
- **Sample messages** for each group
- **Demo products, movies, jobs, and videos**
- **Realistic metadata** (prices, ratings, views, etc.)

## 🔧 Key Features Implementation

### Group Creation
- Custom emoji selection
- Group type selection
- Name and description
- Automatic ID generation

### Group Sharing
- **Link Sharing**: Generate unique invite links
- **QR Code**: Display scannable QR codes
- **Copy to Clipboard**: Quick link copying
- **Share Sheet**: Native share functionality

### Group Management
- Pin/unpin groups
- Delete groups with confirmation
- Edit group settings
- Leave group option

### Dynamic UI Switching
The app automatically renders the appropriate UI based on group type:

```dart
Widget _buildChatView(GroupType type) {
  switch (type) {
    case GroupType.ecommerce:
      return EcommerceView(group: group);
    case GroupType.movies:
      return MoviesView(group: group);
    // ... other types
  }
}
```

## 🎯 Future Enhancements

Potential features to add:
- [ ] Real backend integration
- [ ] User authentication
- [ ] Real-time messaging (WebSocket)
- [ ] Push notifications
- [ ] Media upload
- [ ] Voice/video calls
- [ ] Message reactions
- [ ] Search functionality
- [ ] Dark mode toggle
- [ ] Multi-language support

## 🎨 UI Highlights

### Unique Design Elements
- **Gradient Avatars**: Each group has a unique gradient
- **Type-Specific Icons**: Visual indicators for group types
- **Modern Cards**: Elevated cards with rounded corners
- **Smooth Animations**: Implicit animations throughout
- **Responsive Layout**: Adapts to different screen sizes

### Color Gradients
Each group type uses distinct gradient combinations:
- E-commerce: Purple to Violet
- Movies: Pink to Red
- Jobs: Blue to Cyan
- Videos: Green to Teal
- Live Events: Pink to Yellow
- General: Teal to Purple

## 📄 License

This is a demo project created for educational purposes.

## 👨‍💻 Development

Built with:
- Flutter 3.9.0+
- Dart 3.9.0+
- Riverpod 2.6.1
- Material Design 3

---

**MyChat** - A modern chat experience with dynamic, purpose-driven UIs 🚀
