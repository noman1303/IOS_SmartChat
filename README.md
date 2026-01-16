# 💬 ChatMessage App (SwiftUI)

A modern Chat Messaging Application built using SwiftUI, designed to demonstrate real-time style chat UI, clean architecture, smooth scrolling, and message state management. This project is ideal for learning SwiftUI, interview preparation, and portfolio showcasing.

---

## 📌 Features

- ✅ SwiftUI-based Chat UI
- ✅ Sender & Receiver message bubbles
- ✅ Auto-scroll to latest message
- ✅ Dynamic message list using ScrollViewReader
- ✅ Clean MVVM-style structure
- ✅ Keyboard-friendly layout
- ✅ Reusable message components
- ✅ Fully customizable UI

---

## 📱 App Preview

- **Left-aligned messages** → Receiver
- **Right-aligned messages** → Sender
- Chat automatically scrolls to the latest message
- Smooth animations for message insertion

---

## 🏗️ Project Architecture

```
ChatMessageApp
│
├── Models
│   └── ChatMessage.swift
│
├── ViewModels
│   └── ChatViewModel.swift
│
├── Views
│   ├── ChatView.swift
│   ├── MessageBubbleView.swift
│   └── MessageInputView.swift
│
└── ChatMessageApp.swift
```

---

## 🧱 Core Components Explained

### 1️⃣ ChatMessage Model

```swift
struct ChatMessage: Identifiable {
    let id = UUID()
    let text: String
    let isFromCurrentUser: Bool
}
```

**Explanation:**
- `Identifiable` → Required for SwiftUI lists
- `UUID()` → Unique identity for each message
- `isFromCurrentUser` → Determines bubble alignment

---

### 2️⃣ ChatViewModel

```swift
class ChatViewModel: ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var currentText: String = ""

    func sendMessage() {
        guard !currentText.isEmpty else { return }

        let newMessage = ChatMessage(
            text: currentText,
            isFromCurrentUser: true
        )

        messages.append(newMessage)
        currentText = ""
    }
}
```

**Why this matters:**
- `@ObservableObject` → Allows UI to react to data changes
- `@Published` → Automatically updates the UI
- Separation of logic from UI (MVVM)

---

### 3️⃣ ChatView (Main Screen)

```swift
struct ChatView: View {
    @StateObject private var viewModel = ChatViewModel()

    var body: some View {
        VStack {
            messageList
            MessageInputView(viewModel: viewModel)
        }
    }
}
```

**Key points:**
- `@StateObject` → Keeps ViewModel alive
- `VStack` → Vertical chat layout
- Clean separation of UI blocks

---

### 4️⃣ Message List with Auto-Scroll

```swift
ScrollViewReader { proxy in
    ScrollView {
        VStack(spacing: 12) {
            ForEach(viewModel.messages) { message in
                MessageBubbleView(message: message)
                    .id(message.id)
            }
        }
        .padding()
    }
    .onChange(of: viewModel.messages.count) { _ in
        if let lastID = viewModel.messages.last?.id {
            proxy.scrollTo(lastID, anchor: .bottom)
        }
    }
}
```

**How scrolling works:**
- `ScrollViewReader` → Gives programmatic scroll control
- `.scrollTo()` → Scrolls to the last message
- Triggers when message count changes

---

### 5️⃣ Message Bubble UI

```swift
struct MessageBubbleView: View {
    let message: ChatMessage

    var body: some View {
        HStack {
            if message.isFromCurrentUser {
                Spacer()
            }

            Text(message.text)
                .padding()
                .background(
                    message.isFromCurrentUser ? Color.blue : Color.gray.opacity(0.3)
                )
                .foregroundColor(
                    message.isFromCurrentUser ? .white : .black
                )
                .cornerRadius(16)

            if !message.isFromCurrentUser {
                Spacer()
            }
        }
    }
}
```

**Logic Explained:**
- `Spacer()` → Controls left/right alignment
- Background color depends on sender
- Rounded corners for chat bubble effect

---

### 6️⃣ Message Input Field

```swift
struct MessageInputView: View {
    @ObservedObject var viewModel: ChatViewModel

    var body: some View {
        HStack {
            TextField("Type a message", text: $viewModel.currentText)
                .textFieldStyle(RoundedBorderTextFieldStyle())

            Button("Send") {
                viewModel.sendMessage()
            }
        }
        .padding()
    }
}
```

**Important Concepts:**
- `@ObservedObject` → Observes ViewModel changes
- Two-way binding using `$`
- Button triggers message sending

---

## 🔄 Data Flow

```
User types message
       ↓
ViewModel updates state
       ↓
messages array changes
       ↓
SwiftUI re-renders UI
       ↓
Auto-scroll to latest message
```

---

## 🧠 SwiftUI Concepts Used

- `@StateObject`
- `@ObservedObject`
- `@Published`
- `ScrollViewReader`
- `ForEach`
- MVVM Architecture
- Declarative UI

---

## 🚀 How to Run the Project

1. Open Xcode
2. Create a SwiftUI App
3. Replace content with this project code
4. Run on iOS Simulator / Real Device

---

## 🎯 Use Cases

- SwiftUI Learning
- Chat UI practice
- Interview demonstration
- Portfolio project
- Foundation for real-time chat apps (Firebase / WebSockets)

---

## 🔮 Future Improvements

- 🔔 Typing indicator
- 🟢 Online / offline status
- 🕒 Message timestamps
- 🔥 Firebase integration
- 📎 Image & media messages
- 🎤 Voice messages
 
