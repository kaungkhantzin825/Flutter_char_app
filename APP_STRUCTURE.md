# MyChat - App Structure Guide

## 📱 Screen Flow

```
┌─────────────────────────────────────────────────────────────┐
│                        App Launch                            │
│                           main.dart                          │
└──────────────────────┬──────────────────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────────────────┐
│                      Home Screen                             │
│                   (Group List View)                          │
│                                                              │
│  ┌──────────────────────────────────────────────┐          │
│  │ PINNED                                        │          │
│  │ ┌──────────────────────────────────────┐    │          │
│  │ │ 🛒 Tech Gadgets Store          [3]   │    │          │
│  │ │ Latest electronics...                 │    │          │
│  │ └──────────────────────────────────────┘    │          │
│  │ ┌──────────────────────────────────────┐    │          │
│  │ │ 🔴 Live Concert Tonight       [50]   │    │          │
│  │ │ Live in 30 minutes!                  │    │          │
│  │ └──────────────────────────────────────┘    │          │
│  └──────────────────────────────────────────────┘          │
│                                                              │
│  ┌──────────────────────────────────────────────┐          │
│  │ ALL CHATS                                     │          │
│  │ ┌──────────────────────────────────────┐    │          │
│  │ │ 🎬 Netflix & Chill            [12]   │    │          │
│  │ │ Check out this new series!           │    │          │
│  │ └──────────────────────────────────────┘    │          │
│  │ ... more groups ...                          │          │
│  └──────────────────────────────────────────────┘          │
│                                                              │
│                                    [+ New Group]             │
└──────────────────────┬──────────────────────────────────────┘
                       │
        ┌──────────────┼──────────────┐
        │              │              │
        ▼              ▼              ▼
┌──────────────┐ ┌──────────────┐ ┌──────────────┐
│ Tap Group    │ │ Tap Info     │ │ Tap + Button │
└──────┬───────┘ └──────┬───────┘ └──────┬───────┘
       │                │                │
       ▼                ▼                ▼
┌──────────────┐ ┌──────────────┐ ┌──────────────┐
│ Chat Screen  │ │ Group Info   │ │ Create Group │
│ (Dynamic UI) │ │ Screen       │ │ Screen       │
└──────────────┘ └──────────────┘ └──────────────┘
```

## 🎯 Chat Screen - Dynamic Views

```
Chat Screen (chat_screen.dart)
       │
       ├─ Checks group.type
       │
       ├─ GroupType.ecommerce ──────► EcommerceView
       │                               ├─ Product Grid
       │                               ├─ Product Cards
       │                               └─ Chat Input
       │
       ├─ GroupType.movies ──────────► MoviesView
       │                               ├─ Featured Banner
       │                               ├─ Movie List
       │                               └─ Chat Input
       │
       ├─ GroupType.jobs ────────────► JobsView
       │                               ├─ Job Cards
       │                               ├─ Apply Buttons
       │                               └─ Chat Input
       │
       ├─ GroupType.videos ──────────► VideosView
       │                               ├─ Video Feed
       │                               ├─ Thumbnails
       │                               └─ Chat Input
       │
       ├─ GroupType.liveEvents ──────► LiveEventsView
       │                               ├─ Live Stream
       │                               ├─ Chat Overlay
       │                               └─ Engagement
       │
       └─ GroupType.general ─────────► GeneralChatView
                                       ├─ Chat Bubbles
                                       ├─ Timestamps
                                       └─ Chat Input
```

## 📂 File Structure

```
flutter_application_1/
│
├── lib/
│   ├── main.dart                          # App entry point
│   │   └── MyApp (MaterialApp)
│   │       └── HomeScreen
│   │
│   ├── models/                            # Data Models
│   │   ├── chat_group.dart               # Group model
│   │   │   └── ChatGroup class
│   │   │       ├── id, name, description
│   │   │       ├── type, avatarUrl
│   │   │       ├── messages, memberCount
│   │   │       └── inviteLink, isPinned
│   │   │
│   │   ├── message.dart                  # Message model
│   │   │   └── Message class
│   │   │       ├── id, senderId, content
│   │   │       ├── type, timestamp
│   │   │       └── metadata
│   │   │
│   │   └── group_type.dart               # Group type enum
│   │       └── GroupType enum
│   │           ├── ecommerce
│   │           ├── movies
│   │           ├── jobs
│   │           ├── videos
│   │           ├── liveEvents
│   │           └── general
│   │
│   ├── providers/                         # State Management
│   │   └── groups_provider.dart          # Riverpod provider
│   │       └── GroupsNotifier
│   │           ├── addGroup()
│   │           ├── updateGroup()
│   │           ├── deleteGroup()
│   │           ├── togglePin()
│   │           ├── addMessage()
│   │           ├── markAsRead()
│   │           └── generateInviteLink()
│   │
│   ├── screens/                           # Full-page Screens
│   │   ├── home_screen.dart              # Main screen
│   │   │   └── Shows group list
│   │   │       ├── Pinned section
│   │   │       ├── All chats section
│   │   │       └── New group FAB
│   │   │
│   │   ├── chat_screen.dart              # Chat view
│   │   │   └── Dynamic UI switcher
│   │   │       └── Renders appropriate view
│   │   │
│   │   ├── create_group_screen.dart      # Group creation
│   │   │   └── Form with:
│   │   │       ├── Emoji selector
│   │   │       ├── Name input
│   │   │       ├── Description input
│   │   │       └── Type selector
│   │   │
│   │   └── group_info_screen.dart        # Group settings
│   │       └── Shows:
│   │           ├── Group details
│   │           ├── Share options
│   │           ├── Settings
│   │           └── Danger zone
│   │
│   └── widgets/                           # Reusable Widgets
│       ├── group_list_item.dart          # List item widget
│       │   └── Shows:
│       │       ├── Gradient avatar
│       │       ├── Group name
│       │       ├── Last message
│       │       ├── Time
│       │       └── Unread badge
│       │
│       └── chat_views/                    # Type-specific views
│           ├── ecommerce_view.dart       # Product grid
│           ├── movies_view.dart          # Movie cards
│           ├── jobs_view.dart            # Job board
│           ├── videos_view.dart          # Video feed
│           ├── live_events_view.dart     # Live stream
│           └── general_chat_view.dart    # Chat bubbles
│
├── pubspec.yaml                           # Dependencies
├── README_MYCHAT.md                       # Full documentation
├── QUICK_START_MYCHAT.md                  # Quick start guide
├── FEATURES_SHOWCASE.md                   # Features overview
└── APP_STRUCTURE.md                       # This file
```

## 🔄 Data Flow

```
User Action
    │
    ▼
Widget (UI)
    │
    ▼
ref.read(groupsProvider.notifier).method()
    │
    ▼
GroupsNotifier (State Management)
    │
    ├─ Updates state
    │
    ▼
state = [...newState]
    │
    ▼
ref.watch(groupsProvider)
    │
    ▼
Widget Rebuilds (UI Updates)
```

## 🎨 UI Component Hierarchy

### Home Screen
```
Scaffold
└── AppBar
    ├── Title: "MyChat"
    ├── Search Icon
    └── Menu Icon
└── Body: ListView
    ├── "PINNED" Section
    │   └── GroupListItem (for each pinned)
    ├── Divider
    └── "ALL CHATS" Section
        └── GroupListItem (for each unpinned)
└── FloatingActionButton
    └── "New Group"
```

### Chat Screen (E-commerce Example)
```
Scaffold
└── AppBar
    ├── Back Button
    ├── Group Avatar + Name
    ├── Video Call Icon
    ├── Voice Call Icon
    └── Info Icon
└── Body: EcommerceView
    ├── GridView (Products)
    │   └── ProductCard (for each product)
    │       ├── Image Container
    │       ├── Product Name
    │       ├── Price
    │       └── Rating
    └── Chat Input
        ├── TextField
        └── Send Button
```

### Group Info Screen
```
Scaffold
└── AppBar
    ├── Back Button
    ├── Title: "Group Info"
    └── Edit Icon
└── Body: ListView
    ├── Group Header
    │   ├── Large Avatar
    │   ├── Group Name
    │   ├── Description
    │   └── Member Count
    ├── Divider
    ├── Share Section
    │   ├── Share Link
    │   └── QR Code
    ├── Divider
    ├── Settings Section
    │   ├── Notifications
    │   ├── Pin/Unpin
    │   └── Theme
    ├── Divider
    └── Danger Zone
        ├── Leave Group
        └── Delete Group
```

### Create Group Screen
```
Scaffold
└── AppBar
    ├── Back Button
    └── Title: "Create Group"
└── Body: Form
    ├── Emoji Preview (Large)
    ├── Emoji Grid Selector
    ├── Name TextField
    ├── Description TextField
    ├── "Group Type" Label
    ├── RadioListTile (for each type)
    │   ├── E-commerce
    │   ├── Movies
    │   ├── Jobs
    │   ├── Videos
    │   ├── Live Events
    │   └── General
    └── Create Button
```

## 🔌 State Management Flow

### Riverpod Provider Setup
```dart
// Provider Definition
final groupsProvider = StateNotifierProvider<GroupsNotifier, List<ChatGroup>>(
  (ref) => GroupsNotifier()
);

// In Widget
class HomeScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch for changes
    final groups = ref.watch(groupsProvider);
    
    // Read for actions
    ref.read(groupsProvider.notifier).addGroup(newGroup);
  }
}
```

### State Updates
```
1. User taps "Create Group"
   └─► Navigator.push(CreateGroupScreen)

2. User fills form and taps "Create"
   └─► ref.read(groupsProvider.notifier).addGroup(newGroup)

3. GroupsNotifier updates state
   └─► state = [...state, newGroup]

4. All widgets watching groupsProvider rebuild
   └─► HomeScreen shows new group in list

5. Navigator.pop() returns to HomeScreen
   └─► New group is visible
```

## 🎯 Key Interactions

### Creating a Group
```
HomeScreen
    │ Tap FAB
    ▼
CreateGroupScreen
    │ Fill form
    │ Select type
    │ Tap Create
    ▼
groupsProvider.notifier.addGroup()
    │ State updates
    ▼
HomeScreen (auto-updates)
    │ New group appears
    ▼
User sees new group
```

### Sharing a Group
```
ChatScreen
    │ Tap Info icon
    ▼
GroupInfoScreen
    │ Tap "Share Link"
    ▼
generateInviteLink()
    │ Creates unique URL
    ▼
Share.share()
    │ Opens share sheet
    ▼
User shares via app
```

### Deleting a Group
```
GroupInfoScreen
    │ Tap "Delete Group"
    ▼
AlertDialog
    │ Confirm deletion
    ▼
groupsProvider.notifier.deleteGroup()
    │ State updates
    ▼
Navigator.pop() × 3
    │ Close all screens
    ▼
HomeScreen (auto-updates)
    │ Group removed
    ▼
SnackBar shows confirmation
```

## 📊 Data Models

### ChatGroup
```dart
class ChatGroup {
  String id;              // Unique identifier
  String name;            // "Tech Gadgets Store"
  String description;     // "Latest electronics..."
  GroupType type;         // GroupType.ecommerce
  String avatarUrl;       // "🛒"
  List<Message> messages; // All messages
  int memberCount;        // 1234
  DateTime createdAt;     // Creation timestamp
  String? inviteLink;     // "https://mychat.app/join/abc123"
  bool isPinned;          // true/false
  int unreadCount;        // 3
}
```

### Message
```dart
class Message {
  String id;              // Unique identifier
  String senderId;        // "u1"
  String senderName;      // "John Doe"
  String senderAvatar;    // "👤"
  String content;         // "Hello world"
  MessageType type;       // MessageType.text
  DateTime timestamp;     // Message time
  Map<String, dynamic>? metadata; // Extra data
}
```

## 🎨 Theme System

### Light Theme
```dart
ColorScheme.fromSeed(
  seedColor: Color(0xFF6C5CE7),  // Purple
  brightness: Brightness.light,
)
scaffoldBackgroundColor: Color(0xFFF8F9FA)  // Light gray
```

### Gradient System
```dart
// Each group type has unique gradient
final gradients = [
  [Color(0xFF667EEA), Color(0xFF764BA2)],  // Purple
  [Color(0xFFF093FB), Color(0xFFF5576C)],  // Pink
  [Color(0xFF4FACFE), Color(0xFF00F2FE)],  // Blue
  [Color(0xFF43E97B), Color(0xFF38F9D7)],  // Green
  [Color(0xFFFA709A), Color(0xFFFEE140)],  // Yellow
  [Color(0xFF30CFD0), Color(0xFF330867)],  // Teal
];
```

---

**MyChat** - Clean architecture, beautiful design 🏗️
