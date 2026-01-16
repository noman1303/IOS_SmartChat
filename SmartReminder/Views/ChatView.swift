import SwiftUI
import FirebaseAuth
import PhotosUI
import AVKit

struct ChatView: View {

    // MARK: - Dependencies
    @StateObject var vm: ChatViewModel
    let otherUserName: String

    // MARK: - Input
    @State private var messageText = ""
    @State private var selectedItem: PhotosPickerItem?

    // MARK: - Reply / Edit / Delete
    @State private var editingMessage: MessageModel?
    @State private var editedText = ""
    @State private var actionMessage: MessageModel?
    @State private var showActionDialog = false

    // MARK: - Audio
    @State private var isRecording = false
    @State private var recordingURL: URL?

    var body: some View {
        ZStack {
            VStack {
                // Messages list
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(spacing: 10) {

                            ForEach(vm.messages) { msg in
                                messageRow(msg)
                                    .id(msg.id)
                            }

                            // Typing indicator (WhatsApp-style bottom)
                            if vm.isTyping {
                                HStack {
                                    Text("typing…")
                                        .font(.caption)
                                        .foregroundColor(.black)
                                        .padding(10)
                                        .background(Color.gray.opacity(0.2))
                                        .cornerRadius(12)
                                    Spacer()
                                }
                                .padding(.horizontal)
                            }
                        }
                    }
                    .onChange(of: vm.messages.count) { _ in
                        if let last = vm.messages.last {
                            proxy.scrollTo(last.id, anchor: .bottom)
                        }
                    }
                }

                // Reply preview bar
                if let reply = vm.replyingTo {
                    replyPreviewBar(reply)
                }

                Divider()
                inputBar
            }

            // Edit popup overlay
            if let msg = editingMessage {
                editPopup(for: msg)
            }
        }
        .toolbar {
            ToolbarItem(placement: .principal) {
                VStack(spacing: 2) {
                    Text(otherUserName)
                        .font(.headline)

                    if let user = vm.otherUser {
                        if user.isOnline {
                            Text("Online")
                                .font(.caption)
                                .foregroundColor(.green)
                        } else if let lastSeen = user.lastSeen {
                            Text("Last seen \(lastSeen.formatted(.relative(presentation: .named)))")
                                .font(.caption2)
                                .foregroundColor(.gray)
                        }
                    }
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                NavigationLink {
                    ScheduleMessageView()
                } label: {
                    Image(systemName: "clock.badge.plus")
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        // Long-press action menu
        .confirmationDialog(
            "Message options",
            isPresented: $showActionDialog,
            titleVisibility: .visible
        ) {
            if let msg = actionMessage {

                Button("Reply") {
                    vm.replyingTo = msg
                }

                if msg.senderId == Auth.auth().currentUser?.uid,
                   msg.type == "text",
                   !msg.isDeleted {

                    Button("Edit") {
                        editingMessage = msg
                        editedText = msg.text ?? ""
                    }

                    let diff = Date().timeIntervalSince(msg.timestamp)
                    if diff <= 30 * 60 {
                        Button("Delete", role: .destructive) {
                            vm.deleteMessage(msg)
                        }
                    }
                }

                Button("Cancel", role: .cancel) {}
            }
        }
    }

    // MARK: - Message Row
    private func messageRow(_ msg: MessageModel) -> some View {
        HStack {
            if msg.senderId == Auth.auth().currentUser?.uid {
                Spacer()
                MessageBubbleView(
                    msg: msg,
                    isMe: true,
                    otherUserName: otherUserName,
                    onReply: { vm.replyingTo = msg },
                    onLongPress: {
                        actionMessage = msg
                        showActionDialog = true
                    }
                )
            } else {
                MessageBubbleView(
                    msg: msg,
                    isMe: false,
                    otherUserName: otherUserName,
                    onReply: { vm.replyingTo = msg },
                    onLongPress: {
                        actionMessage = msg
                        showActionDialog = true
                    }
                )
                Spacer()
            }
        }
        .padding(.horizontal)
    }

    // MARK: - Reply Preview Bar
    private func replyPreviewBar(_ msg: MessageModel) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Replying to")
                    .font(.caption)
                    .foregroundColor(.black)

                Text(msg.text ?? msg.type.capitalized)
                    .font(.subheadline)
                    .lineLimit(1)
            }

            Spacer()

            Button {
                vm.replyingTo = nil
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .foregroundColor(.black)
            }
        }
        .padding(8)
        .background(Color.gray.opacity(0.15))
        .cornerRadius(10)
        .padding(.horizontal)
    }

    // MARK: - Edit Popup
    private func editPopup(for msg: MessageModel) -> some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture { editingMessage = nil }

            VStack(spacing: 16) {
                Text("Edit message")
                    .font(.headline)

                TextField("Message", text: $editedText)
                    .textFieldStyle(.roundedBorder)

                HStack {
                    Button("Cancel") {
                        editingMessage = nil
                    }

                    Spacer()

                    Button("Update") {
                        vm.editMessage(messageId: msg.id, newText: editedText)
                        editingMessage = nil
                    }
                    .disabled(editedText.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .padding()
            .frame(maxWidth: 300)
            .background(Color(.systemBackground))
            .cornerRadius(14)
            .shadow(radius: 20)
        }
    }

    // MARK: - Input Bar
    private var inputBar: some View {
        HStack(spacing: 10) {

            PhotosPicker(
                selection: $selectedItem,
                matching: .any(of: [.images, .videos])
            ) {
                Image(systemName: "paperclip")
                    .font(.title2)
            }
            .onChange(of: selectedItem) { handleMedia($0) }

            TextField("Message", text: $messageText)
                .textFieldStyle(.roundedBorder)
                .onChange(of: messageText) { _ in
                    vm.setTyping(true)
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                        vm.setTyping(false)
                    }
                }

            // Hold-to-record mic
            ZStack {
                Circle()
                    .fill(isRecording ? Color.red : Color.gray.opacity(0.2))
                    .frame(width: 46, height: 46)

                Image(systemName: "mic.fill")
                    .foregroundColor(isRecording ? .white : .primary)
            }
            .onLongPressGesture(
                minimumDuration: 0.3,
                pressing: { pressing in
                    if pressing {
                        if !isRecording {
                            isRecording = true
                            recordingURL = AudioRecorderManager.shared.startRecording()
                        }
                    } else {
                        if isRecording {
                            isRecording = false
                            AudioRecorderManager.shared.stopRecording()

                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                uploadAudio()
                            }
                        }
                    }
                },
                perform: {}
            )

            Button("Send") {
                vm.sendText(messageText)
                messageText = ""
            }
            .disabled(messageText.trimmingCharacters(in: .whitespaces).isEmpty)
        }
        .padding()
    }

    // MARK: - Media Upload
    private func handleMedia(_ item: PhotosPickerItem?) {
        guard let item else { return }

        let isVideo = item.supportedContentTypes.contains(where: { $0.conforms(to: .movie) })
        let mediaType = isVideo ? "video" : "image"

        item.loadTransferable(type: Data.self) { result in
            DispatchQueue.main.async {
                if case .success(let data?) = result {
                    MediaUploadManager.shared.upload(
                        data: data,
                        folder: mediaType
                    ) { url in
                        if let url {
                            vm.sendMedia(type: mediaType, url: url)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Audio Upload
    private func uploadAudio() {
        guard let url = recordingURL else { return }

        do {
            let data = try Data(contentsOf: url)

            MediaUploadManager.shared.upload(
                data: data,
                folder: "audio"
            ) { url in
                if let url {
                    vm.sendMedia(type: "audio", url: url)
                }
            }
        } catch {
            print("❌ Audio error:", error.localizedDescription)
        }
    }
}
struct MessageBubbleView: View {

    let msg: MessageModel
    let isMe: Bool
    let otherUserName: String
    let onReply: () -> Void
    let onLongPress: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {

            // Deleted message
            if msg.isDeleted {
                Text("This message was deleted")
                    .italic()
                    .foregroundColor(.gray)
            } else {

                // Reply preview
                if let reply = msg.replyTo {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(reply.senderId == Auth.auth().currentUser?.uid ? "You" : otherUserName)
                            .font(.caption2)
                            .foregroundColor(.blue)

                        Text(reply.type == "text" ? (reply.text ?? "") : reply.type.capitalized)
                            .font(.caption)
                            .lineLimit(1)
                            .foregroundColor(.black)
                    }
                    .padding(6)
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(8)
                }

                messageContent
            }

            if msg.isEdited {
                Text("edited")
                    .font(.caption2)
                    .foregroundColor(.white)
            }

            Text(msg.timestamp.formatted(date: .omitted, time: .shortened))
                .font(.caption2)
                .foregroundColor(.black)
        }
        .padding(10)
        .background(isMe ? Color.blue : Color.gray.opacity(0.2))
        .cornerRadius(12)

        // Swipe → Reply (both sides)
        .gesture(
            DragGesture(minimumDistance: 20)
                .onEnded { value in
                    if abs(value.translation.width) > 60 {
                        onReply()
                    }
                }
        )

        // Long press → Edit / Delete
        .onLongPressGesture {
            onLongPress()
        }
    }

    // MARK: - Message Content
    @ViewBuilder
    private var messageContent: some View {
        switch msg.type {

        case "text":
            Text(msg.text ?? "")
                .foregroundColor(isMe ? .white : .black)

        case "image":
            if let url = msg.mediaURL,
               let imageURL = URL(string: url) {
                AsyncImage(url: imageURL) { phase in
                    if let image = phase.image {
                        image
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: 220)
                            .cornerRadius(12)
                    } else if phase.error != nil {
                        Text("Failed to load image")
                    } else {
                        ProgressView()
                    }
                }
            }
        case "video":
            if let urlString = msg.mediaURL,
               let videoURL = URL(string: urlString) {

                VideoPlayer(player: AVPlayer(url: videoURL))
                    .frame(width: 220, height: 160)
                    .cornerRadius(12)
            }

        case "audio":
            if let url = msg.mediaURL {
                AudioMessageView(audioURL: url)
            }

        default:
            EmptyView()
        }
    }
}
