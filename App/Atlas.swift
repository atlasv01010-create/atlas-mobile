import SwiftUI
import LocalAuthentication

@main
struct AtlasApp: App {
    var body: some Scene { WindowGroup { Home().preferredColorScheme(.dark) } }
}

struct Sky: View {
    var body: some View {
        ZStack {
            Color(red: 0.045, green: 0.037, blue: 0.092)
            RadialGradient(colors: [.purple.opacity(0.34), .clear], center: .topTrailing, startRadius: 0, endRadius: 480)
            RadialGradient(colors: [.indigo.opacity(0.34), .clear], center: .bottomLeading, startRadius: 0, endRadius: 370)
            Canvas { context, size in
                for i in 1...115 {
                    let x = CGFloat(i * 673 % 997) / 997 * size.width
                    let y = CGFloat(i * i * 97 % 991) / 991 * size.height
                    let d = CGFloat(i % 3 + 1) * 0.65
                    context.fill(Path(ellipseIn: CGRect(x: x,y: y,width: d,height: d)), with: .color(.white.opacity(0.36)))
                }
            }
        }.ignoresSafeArea()
    }
}

struct Home: View {
    @StateObject private var session = Session()
    @Environment(\.scenePhase) private var phase
    @AppStorage("protect") private var protect = false
    @State private var locked = false
    @State private var settings = false
    @State private var confirm = false
    @State private var notice = ""
    @State private var authenticating = false
    private let lavender = Color(red: 0.79,green: 0.69,blue: 1)

    var body: some View {
        ZStack {
            Sky()
            if session.started {
                VStack(spacing: 0) {
                    HStack(spacing: 16) {
                        if session.compact {
                            tool("list.bullet","Chats") { session.chat=false; session.updateLayout() }
                            tool("bubble.left","Conversation") { session.chat=true; session.updateLayout() }
                        }
                        Spacer()
                        Text("Atlas").font(.system(.title3,design:.rounded,weight:.black))
                        Spacer()
                        tool("moon.fill","Sleep") { sleep() }
                        tool("slider.horizontal.3","Settings") { settings=true }
                    }.padding(.horizontal,14).foregroundStyle(lavender)
                    if session.busy { ProgressView().tint(lavender) }
                    if let error = session.error {
                        Text(error).padding()
                        Button("Retry") { session.open() }.buttonStyle(.bordered)
                    }
                    WebPane(session:session).frame(maxWidth:.infinity,maxHeight:.infinity)
                }.opacity(locked || phase != .active ? 0 : 1).accessibilityHidden(locked)
            }
            if !session.started || locked { cover }
            if phase != .active { Sky() }
        }
        .onChange(of:phase) { _, new in
            if new == .background && protect && session.started { settings=false; sleep() }
        }
        .sheet(isPresented:$settings) {
            NavigationStack {
                Form {
                    Section("Display") {
                        Toggle("Phone layout",isOn:$session.compact)
                            .onChange(of:session.compact) { _,_ in session.updateLayout() }
                        Button("Reload WhatsApp Web") { settings=false; session.open() }
                    }
                    Section("Privacy") {
                        Toggle("Lock when backgrounded",isOn:$protect)
                        Button("Sleep now") { settings=false; sleep() }
                    }
                    Section {
                        Button("Clear local session",role:.destructive) { confirm=true }
                    } footer: { Text("Remove this linked device in WhatsApp too. Clearing Atlas only deletes its local web data.") }
                    Text("Atlas Mobile  0.1.0  ·  Unofficial test build").font(.footnote)
                }.scrollContentBackground(.hidden).background(Sky()).tint(lavender)
                .navigationTitle("Atlas Settings")
                .toolbar { Button("Done") { settings=false } }
                .confirmationDialog("Clear Atlas on this iPhone?",isPresented:$confirm) {
                    Button("Clear session",role:.destructive) { settings=false; session.clear() }
                }
            }
        }
    }
    private func tool(_ symbol:String,_ title:String,_ action:@escaping () -> Void) -> some View {
        Button(action:action) { Image(systemName:symbol).frame(width:40,height:46) }.accessibilityLabel(Text(title))
    }
    private var cover: some View {
        ScrollView {
            VStack(spacing:20) {
                Image(systemName:"moon.stars.fill").font(.system(size:66)).foregroundStyle(lavender)
                    .shadow(color:.purple.opacity(0.6),radius:24)
                Text(locked ? "Sleep Mode" : "Atlas").font(.system(size:48,weight:.black,design:.rounded))
                Text(locked ? "Your chats are hidden." : "MOBILE    /    0.1.0").tracking(2).font(.caption.bold()).foregroundStyle(lavender)
                if !locked {
                    VStack(alignment:.leading,spacing:14) {
                        Label("Link your iPhone",systemImage:"link").font(.headline)
                        Text("Open WhatsApp Web below. If available, choose Link with phone number. Enter the code only in the official WhatsApp app under Linked Devices.")
                        Text("Experimental, unofficial client. Use a test account. Keep WhatsApp installed for notifications.").foregroundStyle(.secondary)
                    }.font(.subheadline).padding(22).background(.thinMaterial,in:RoundedRectangle(cornerRadius:24))
                }
                Button {
                    if locked { unlock() } else { session.open() }
                } label: {
                    Text(locked ? "Unlock Atlas" : "Open WhatsApp Web").bold().frame(maxWidth:.infinity).padding(.vertical,10)
                }.buttonStyle(.borderedProminent).tint(lavender).foregroundStyle(Color.black)
                    .disabled(session.resetting || authenticating)
                if !notice.isEmpty { Text(notice).font(.footnote) }
            }.padding(26).frame(maxWidth:500).padding(.top,58).frame(maxWidth:.infinity)
        }
    }
    private func sleep() { notice=""; locked=true }
    private func unlock() {
        authenticating=true
        Task { @MainActor in
            defer { authenticating=false }
            do {
                if try await LAContext().evaluatePolicy(.deviceOwnerAuthentication,localizedReason:"Unlock your Atlas chats") {
                    locked=false; notice=""
                }
            } catch { notice="Unlock canceled or unavailable. Check your device passcode and try again." }
        }
    }
}
