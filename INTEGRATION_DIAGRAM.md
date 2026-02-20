# MyChat Integration Architecture Diagram

## Complete System Overview

```
┌─────────────────────────────────────────────────────────────────────┐
│                         FLUTTER APPLICATION                         │
│                                                                     │
│  ┌───────────────────────────────────────────────────────────────┐ │
│  │                      UI LAYER (Screens)                       │ │
│  │                                                               │ │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐    │ │
│  │  │  Login   │  │   Home   │  │  Create  │  │   Chat   │    │ │
│  │  │  Screen  │  │  Screen  │  │  Group   │  │  Screen  │    │ │
│  │  └────┬─────┘  └────┬─────┘  └────┬─────┘  └────┬─────┘    │ │
│  └───────┼─────────────┼─────────────┼─────────────┼───────────┘ │
│          │             │             │             │             │
│  ┌───────▼─────────────▼─────────────▼─────────────▼───────────┐ │
│  │              STATE MANAGEMENT (Riverpod 3.x)                │ │
│  │                                                              │ │
│  │  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │ │
│  │  │ Auth         │  │ Chat List    │  │ Chat         │     │ │
│  │  │ Provider     │  │ Provider     │  │ Messages     │     │ │
│  │  │              │  │              │  │ Provider     │     │ │
│  │  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘     │ │
│  └─────────┼──────────────────┼──────────────────┼────────────┘ │
│            │                  │                  │              │
│  ┌─────────▼──────────────────▼──────────────────▼────────────┐ │
│  │                    SERVICES LAYER                          │ │
│  │                                                            │ │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐ │ │
│  │  │   Auth   │  │   Chat   │  │ Message  │  │  Socket  │ │ │
│  │  │ Service  │  │ Service  │  │ Service  │  │ Service  │ │ │
│  │  │          │  │          │  │          │  │          │ │ │
│  │  │ (Dio)    │  │ (Dio)    │  │ (Dio)    │  │(Socket.IO)│ │ │
│  │  └────┬─────┘  └────┬─────┘  └────┬─────┘  └────┬─────┘ │ │
│  └───────┼─────────────┼─────────────┼─────────────┼────────┘ │
└──────────┼─────────────┼─────────────┼─────────────┼──────────┘
           │             │             │             │
           │ HTTP        │ HTTP        │ HTTP        │ WebSocket
           │ REST        │ REST        │ REST        │ Real-time
           │             │             │             │
┌──────────▼─────────────▼─────────────▼─────────────▼──────────┐
│                    NETWORK LAYER                               │
│                                                                │
│  ┌──────────────────────────┐  ┌──────────────────────────┐  │
│  │     HTTP REST API        │  │    WebSocket (Socket.IO) │  │
│  │   (Request/Response)     │  │    (Bidirectional)       │  │
│  └────────────┬─────────────┘  └────────────┬─────────────┘  │
└───────────────┼──────────────────────────────┼────────────────┘
                │                              │
                │ Port 3000                    │ Port 3000
                │                              │
┌───────────────▼──────────────────────────────▼────────────────┐
│                   NODE.JS BACKEND SERVER                       │
│                                                                │
│  ┌──────────────────────────────────────────────────────────┐ │
│  │                  EXPRESS.JS FRAMEWORK                    │ │
│  │                                                          │ │
│  │  ┌────────────┐  ┌────────────┐  ┌────────────┐       │ │
│  │  │   Auth     │  │   Chats    │  │  Messages  │       │ │
│  │  │   Routes   │  │   Routes   │  │   Routes   │       │ │
│  │  │            │  │            │  │            │       │ │
│  │  │ /api/auth  │  │ /api/chats │  │/api/messages│      │ │
│  │  └────────────┘  └────────────┘  └────────────┘       │ │
│  └──────────────────────────────────────────────────────────┘ │
│                                                                │
│  ┌──────────────────────────────────────────────────────────┐ │
│  │                  SOCKET.IO SERVER                        │ │
│  │                                                          │ │
│  │  Events:                                                │ │
│  │  • join chat        → Join room                        │ │
│  │  • send message     → Save & broadcast                 │ │
│  │  • typing           → Notify others                    │ │
│  │  • new message      → Broadcast to room                │ │
│  └──────────────────────────────────────────────────────────┘ │
│                                                                │
│  ┌──────────────────────────────────────────────────────────┐ │
│  │                  MIDDLEWARE LAYER                        │ │
│  │                                                          │ │
│  │  • JWT Authentication                                   │ │
│  │  • CORS (Cross-Origin)                                  │ │
│  │  • Body Parser (JSON)                                   │ │
│  │  • Error Handling                                       │ │
│  └──────────────────────────────────────────────────────────┘ │
│                                                                │
│  ┌──────────────────────────────────────────────────────────┐ │
│  │                  DATABASE LAYER (pg)                     │ │
│  └────────────────────────┬─────────────────────────────────┘ │
└───────────────────────────┼───────────────────────────────────┘
                            │
                            │ PostgreSQL Protocol
                            │
┌───────────────────────────▼───────────────────────────────────┐
│                   POSTGRESQL DATABASE                          │
│                                                                │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐       │
│  │    users     │  │    chats     │  │   messages   │       │
│  │              │  │              │  │              │       │
│  │ • id         │  │ • id         │  │ • id         │       │
│  │ • username   │  │ • name       │  │ • chat_id    │       │
│  │ • email      │  │ • is_group   │  │ • user_id    │       │
│  │ • password   │  │ • group_type │  │ • message    │       │
│  │ • full_name  │  │ • avatar     │  │ • timestamp  │       │
│  │ • avatar     │  │ • created_at │  │ • is_read    │       │
│  └──────────────┘  └──────────────┘  └──────────────┘       │
│                                                                │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐       │
│  │chat_members  │  │invite_links  │  │    calls     │       │
│  │              │  │              │  │              │       │
│  │ • chat_id    │  │ • chat_id    │  │ • caller_id  │       │
│  │ • user_id    │  │ • invite_code│  │ • receiver_id│       │
│  │ • role       │  │ • expires_at │  │ • call_type  │       │
│  │ • joined_at  │  │ • is_active  │  │ • duration   │       │
│  └──────────────┘  └──────────────┘  └──────────────┘       │
└────────────────────────────────────────────────────────────────┘
```

## Data Flow Diagrams

### 1. User Login Flow

```
┌─────────┐         ┌─────────┐         ┌─────────┐         ┌─────────┐
│ Login   │         │  Auth   │         │ Backend │         │Database │
│ Screen  │         │ Service │         │  API    │         │         │
└────┬────┘         └────┬────┘         └────┬────┘         └────┬────┘
     │                   │                   │                   │
     │ Enter credentials │                   │                   │
     ├──────────────────>│                   │                   │
     │                   │                   │                   │
     │                   │ POST /api/auth/login                 │
     │                   ├──────────────────>│                   │
     │                   │                   │                   │
     │                   │                   │ Verify password   │
     │                   │                   ├──────────────────>│
     │                   │                   │                   │
     │                   │                   │ User data         │
     │                   │                   │<──────────────────┤
     │                   │                   │                   │
     │                   │ JWT Token + User  │                   │
     │                   │<──────────────────┤                   │
     │                   │                   │                   │
     │ Save token        │                   │                   │
     │<──────────────────┤                   │                   │
     │                   │                   │                   │
     │ Navigate to Home  │                   │                   │
     │                   │                   │                   │
```

### 2. Load Chat List Flow

```
┌─────────┐    ┌──────────┐    ┌─────────┐    ┌─────────┐    ┌─────────┐
│  Home   │    │   Chat   │    │  Chat   │    │ Backend │    │Database │
│ Screen  │    │   List   │    │ Service │    │  API    │    │         │
│         │    │ Provider │    │         │    │         │    │         │
└────┬────┘    └────┬─────┘    └────┬────┘    └────┬────┘    └────┬────┘
     │              │               │              │              │
     │ Load chats   │               │              │              │
     ├─────────────>│               │              │              │
     │              │               │              │              │
     │              │ getChats()    │              │              │
     │              ├──────────────>│              │              │
     │              │               │              │              │
     │              │               │ GET /api/chats              │
     │              │               ├─────────────>│              │
     │              │               │              │              │
     │              │               │              │ Query chats  │
     │              │               │              ├─────────────>│
     │              │               │              │              │
     │              │               │              │ Chats + data │
     │              │               │              │<─────────────┤
     │              │               │              │              │
     │              │               │ Chat list    │              │
     │              │               │<─────────────┤              │
     │              │               │              │              │
     │              │ Chat models   │              │              │
     │              │<──────────────┤              │              │
     │              │               │              │              │
     │ Display list │               │              │              │
     │<─────────────┤               │              │              │
     │              │               │              │              │
```

### 3. Real-Time Messaging Flow

```
┌─────────┐  ┌─────────┐  ┌─────────┐  ┌─────────┐  ┌─────────┐  ┌─────────┐
│  Chat   │  │Messages │  │ Socket  │  │ Backend │  │Database │  │ Other   │
│ Screen  │  │Provider │  │ Service │  │Socket.IO│  │         │  │ Users   │
└────┬────┘  └────┬────┘  └────┬────┘  └────┬────┘  └────┬────┘  └────┬────┘
     │            │            │            │            │            │
     │ Open chat  │            │            │            │            │
     ├───────────>│            │            │            │            │
     │            │            │            │            │            │
     │            │ connect()  │            │            │            │
     │            ├───────────>│            │            │            │
     │            │            │            │            │            │
     │            │            │ Socket.IO  │            │            │
     │            │            │ handshake  │            │            │
     │            │            ├───────────>│            │            │
     │            │            │            │            │            │
     │            │            │ Connected  │            │            │
     │            │            │<───────────┤            │            │
     │            │            │            │            │            │
     │            │ joinChat() │            │            │            │
     │            ├───────────>│            │            │            │
     │            │            │            │            │            │
     │            │            │ join chat  │            │            │
     │            │            ├───────────>│            │            │
     │            │            │            │            │            │
     │            │            │ Joined room│            │            │
     │            │            │<───────────┤            │            │
     │            │            │            │            │            │
     │ Type msg   │            │            │            │            │
     ├───────────>│            │            │            │            │
     │            │            │            │            │            │
     │            │sendMessage()            │            │            │
     │            ├───────────>│            │            │            │
     │            │            │            │            │            │
     │            │            │send message│            │            │
     │            │            ├───────────>│            │            │
     │            │            │            │            │            │
     │            │            │            │ Save msg   │            │
     │            │            │            ├───────────>│            │
     │            │            │            │            │            │
     │            │            │            │ Saved      │            │
     │            │            │            │<───────────┤            │
     │            │            │            │            │            │
     │            │            │            │ Broadcast  │            │
     │            │            │            │ new message│            │
     │            │            │            ├────────────┼───────────>│
     │            │            │            │            │            │
     │            │            │new message │            │            │
     │            │            │<───────────┤            │            │
     │            │            │            │            │            │
     │            │ Update UI  │            │            │            │
     │            │<───────────┤            │            │            │
     │            │            │            │            │            │
     │ Show msg   │            │            │            │            │
     │<───────────┤            │            │            │            │
     │            │            │            │            │            │
```

### 4. Create Group Flow

```
┌─────────┐    ┌──────────┐    ┌─────────┐    ┌─────────┐    ┌─────────┐
│ Create  │    │   Chat   │    │  Chat   │    │ Backend │    │Database │
│  Group  │    │   List   │    │ Service │    │  API    │    │         │
│ Screen  │    │ Provider │    │         │    │         │    │         │
└────┬────┘    └────┬─────┘    └────┬────┘    └────┬────┘    └────┬────┘
     │              │               │              │              │
     │ Fill form    │               │              │              │
     │ Click create │               │              │              │
     ├─────────────>│               │              │              │
     │              │               │              │              │
     │              │ createChat()  │              │              │
     │              ├──────────────>│              │              │
     │              │               │              │              │
     │              │               │POST /api/chats              │
     │              │               ├─────────────>│              │
     │              │               │              │              │
     │              │               │              │ Create chat  │
     │              │               │              ├─────────────>│
     │              │               │              │              │
     │              │               │              │ Add creator  │
     │              │               │              │ as admin     │
     │              │               │              ├─────────────>│
     │              │               │              │              │
     │              │               │              │ Chat created │
     │              │               │              │<─────────────┤
     │              │               │              │              │
     │              │               │ Chat data    │              │
     │              │               │<─────────────┤              │
     │              │               │              │              │
     │              │ Success       │              │              │
     │              │<──────────────┤              │              │
     │              │               │              │              │
     │              │ Reload chats  │              │              │
     │              ├──────────────>│              │              │
     │              │               │              │              │
     │ Show success │               │              │              │
     │<─────────────┤               │              │              │
     │              │               │              │              │
     │ Navigate back│               │              │              │
     │              │               │              │              │
```

## Technology Stack

### Frontend (Flutter)
- **Framework**: Flutter 3.x
- **Language**: Dart
- **State Management**: Riverpod 3.x
- **HTTP Client**: Dio
- **WebSocket**: socket_io_client
- **Storage**: flutter_secure_storage
- **UI**: Material Design 3

### Backend (Node.js)
- **Runtime**: Node.js
- **Framework**: Express.js 5.x
- **Real-time**: Socket.IO 4.x
- **Database Driver**: pg (PostgreSQL)
- **Authentication**: JWT (jsonwebtoken)
- **Password**: bcryptjs
- **File Upload**: multer
- **CORS**: cors

### Database
- **DBMS**: PostgreSQL
- **Tables**: 6 (users, chats, messages, chat_members, invite_links, calls)
- **Indexes**: 5 (optimized queries)

## API Endpoints Summary

### Authentication (3)
- POST /api/auth/register
- POST /api/auth/login
- POST /api/auth/logout

### Users (5)
- GET /api/users/me
- PUT /api/users/me
- PUT /api/users/status
- GET /api/users/search
- GET /api/users/:userId

### Chats (9)
- GET /api/chats
- POST /api/chats
- GET /api/chats/:chatId
- PUT /api/chats/:chatId
- POST /api/chats/:chatId/members
- DELETE /api/chats/:chatId/members/:userId
- POST /api/chats/:chatId/leave
- POST /api/chats/:chatId/invite-link
- POST /api/chats/join/:inviteCode

### Messages (5)
- GET /api/messages/:chatId
- POST /api/messages/:chatId
- PUT /api/messages/:chatId/read
- PUT /api/messages/:messageId
- DELETE /api/messages/:messageId

### Calls (4)
- GET /api/calls
- POST /api/calls
- PUT /api/calls/:callId
- DELETE /api/calls/:callId

### Contacts (3)
- GET /api/contacts
- POST /api/contacts
- DELETE /api/contacts/:contactId

**Total**: 29 REST API endpoints + Socket.IO events

## Socket.IO Events

### Client → Server
- `join chat` - Join a chat room
- `send message` - Send a message
- `typing` - User is typing
- `stop typing` - User stopped typing
- `update status` - Update user status

### Server → Client
- `new message` - New message in chat
- `user typing` - Someone is typing
- `user stop typing` - Someone stopped typing
- `user status changed` - User status updated

---

**Last Updated**: February 16, 2026
**Status**: ✅ Complete Integration
