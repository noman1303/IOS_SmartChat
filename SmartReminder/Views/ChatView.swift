import SwiftUI
import FirebaseAuth

struct ChatView: View {

    @StateObject var vm: ChatViewModel
    @State private var text = ""
    @State private var showScheduler = false

    var body: some View {
        VStack {

            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 8) {
                        ForEach(vm.messages) { msg in
                            messageBubble(msg)
                                .id(msg.id)
                        }
                    }
                    .padding()
                }
                .onChange(of: vm.messages.count) { _ in
                    if let last = vm.messages.last {
                        proxy.scrollTo(last.id, anchor: .bottom)
                    }
                }
            }

            inputBar
        }
        .navigationTitle(vm.otherUserName)
        .sheet(isPresented: $showScheduler) {
            ScheduleMessageView { date in
                let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !trimmed.isEmpty else { return }

                vm.schedule(trimmed, at: date)
                text = ""
            }
        }
    }

    private var inputBar: some View {
        HStack(spacing: 8) {
            Button("⏰") {
                showScheduler = true
            }

            TextField("Message", text: $text)
                .textFieldStyle(.roundedBorder)

            Button("Send") {
                let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !trimmed.isEmpty else { return }

                vm.send(trimmed)
                text = ""
            }
        }
        .padding()
        .background(Color(.systemGray6))
    }

    private func messageBubble(_ msg: MessageModel) -> some View {
        HStack {
            if msg.senderId == Auth.auth().currentUser?.uid {
                Spacer()
                bubble(msg, color: .blue, align: .trailing)
            } else {
                bubble(msg, color: .gray.opacity(0.3), align: .leading)
                Spacer()
            }
        }
    }

    private func bubble(_ msg: MessageModel, color: Color, align: Alignment) -> some View {
        VStack(alignment: align == .trailing ? .trailing : .leading, spacing: 4) {
            Text(msg.text)
                .padding(10)
                .background(color)
                .foregroundColor(.white)
                .cornerRadius(12)

            HStack(spacing: 4) {
                if msg.status == "scheduled" {
                    Text("Scheduled")
                        .font(.caption2)
                        .foregroundColor(.orange)
                }

                Text(msg.timestamp, style: .time)
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
        }
        .frame(maxWidth: 260, alignment: align)
    }
}
