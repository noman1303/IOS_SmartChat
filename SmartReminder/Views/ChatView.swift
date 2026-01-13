import SwiftUI
import FirebaseAuth
import PhotosUI

struct ChatView: View {

    // MARK: - Properties
    @StateObject var vm: ChatViewModel
    let otherUserName: String

    @State private var messageText: String = ""
    @State private var selectedItem: PhotosPickerItem?

    // Edit popup
    @State private var editingMessage: MessageModel?
    @State private var editedText: String = ""

    // Audio recording
    @State private var isRecording = false
    @State private var recordingURL: URL?

    // MARK: - Body
    var body: some View {
        ZStack {

            // ===== MAIN CHAT UI =====
            VStack {

                if vm.isTyping {
                    Text("\(otherUserName) is typing...")
                        .font(.caption)
                        .foregroundColor(.gray)
                }

                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(spacing: 8) {
                            ForEach(vm.messages) { msg in
                                messageRow(msg)
                                    .id(msg.id)
                            }
                        }
                    }
                    .onChange(of: vm.messages.count) { _ in
                        if let last = vm.messages.last {
                            proxy.scrollTo(last.id, anchor: .bottom)
                        }
                    }
                }

                Divider()
                inputBar
            }
            .navigationTitle(otherUserName)
            .navigationBarTitleDisplayMode(.inline)

            // ===== EDIT POPUP OVERLAY =====
            if let msg = editingMessage {
                editPopup(for: msg)
            }
        }
    }

    // MARK: - Edit Popup
    private func editPopup(for msg: MessageModel) -> some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture {
                    editingMessage = nil
                }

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
                        vm.editMessage(
                            messageId: msg.id,
                            newText: editedText
                        )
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

    // MARK: - Message Row
    private func messageRow(_ msg: MessageModel) -> some View {
        HStack {
            if msg.senderId == Auth.auth().currentUser?.uid {
                Spacer()
                messageBubble(msg, isMe: true)
            } else {
                messageBubble(msg, isMe: false)
                Spacer()
            }
        }
        .padding(.horizontal)
    }

    // MARK: - Message Bubble
    private func messageBubble(_ msg: MessageModel, isMe: Bool) -> some View {
        VStack(alignment: .leading, spacing: 6) {

            switch msg.type {

            case "text":
                Text(msg.text ?? "")
                    .foregroundColor(isMe ? .white : .black)
                    .onLongPressGesture {
                        if isMe {
                            editingMessage = msg
                            editedText = msg.text ?? ""
                        }
                    }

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
                        } else {
                            ProgressView()
                        }
                    }
                }

            case "audio":
                Button {
                    if let url = msg.mediaURL {
                        AudioPlayerManager.shared.play(urlString: url)
                    }
                } label: {
                    HStack {
                        Image(systemName: "play.fill")
                        Text("Voice message")
                    }
                    .foregroundColor(.blue)
                }

            default:
                EmptyView()
            }

            if msg.isEdited {
                Text("edited")
                    .font(.caption2)
                    .foregroundColor(.gray)
            }

            Text(msg.timestamp.formatted(date: .omitted, time: .shortened))
                .font(.caption2)
                .foregroundColor(.gray)
        }
        .padding(10)
        .background(isMe ? Color.blue : Color.gray.opacity(0.2))
        .cornerRadius(12)
    }

    // MARK: - Input Bar
    private var inputBar: some View {
        HStack(spacing: 10) {

            PhotosPicker(selection: $selectedItem, matching: .images) {
                Image(systemName: "paperclip")
                    .font(.title2)
            }
            .onChange(of: selectedItem) { handleMedia($0) }

            TextField("Message", text: $messageText)
                .textFieldStyle(.roundedBorder)

            // 🎤 HOLD TO RECORD
            ZStack {
                Circle()
                    .fill(isRecording ? Color.red.opacity(0.2) : Color.gray.opacity(0.15))
                    .frame(width: 46, height: 46)

                Image(systemName: "mic.fill")
                    .foregroundColor(isRecording ? .red : .primary)
            }
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        if !isRecording {
                            isRecording = true
                            recordingURL = AudioRecorderManager.shared.startRecording()
                        }
                    }
                    .onEnded { _ in
                        if isRecording {
                            isRecording = false
                            AudioRecorderManager.shared.stopRecording()
                            uploadAudio()
                        }
                    }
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

        item.loadTransferable(type: Data.self) { result in
            DispatchQueue.main.async {
                if case .success(let data?) = result {
                    MediaUploadManager.shared.upload(
                        data: data,
                        folder: "media"
                    ) { url in
                        if let url {
                            vm.sendMedia(type: "image", url: url)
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
