import SwiftUI
import WebKit

@main
struct AerixApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
                .preferredColorScheme(.dark)
        }
    }
}

struct RootView: View {
    @State private var isUnlocked = false
    
    var body: some View {
        if isUnlocked {
            AerixBrowserView()
        } else {
            KeyGateView(isUnlocked: $isUnlocked)
        }
    }
}

struct KeyGateView: View {
    @Binding var isUnlocked: Bool
    @State private var keyInput = ""
    @State private var errorMessage = ""
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 24) {
                Spacer()
                
                Image(systemName: "triangle")
                    .font(.system(size: 90, weight: .bold))
                    .foregroundColor(.white)
                
                Text("AERIX")
                    .font(.system(size: 28, weight: .heavy, design: .rounded))
                    .tracking(6)
                    .foregroundColor(.white)
                
                VStack(spacing: 12) {
                    SecureField("Enter Access Key...", text: $keyInput)
                        .padding()
                        .background(Color(white: 0.12))
                        .cornerRadius(12)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.15)))
                        .foregroundColor(.white)
                    
                    if !errorMessage.isEmpty {
                        Text(errorMessage)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                    
                    Button(action: verifyKey) {
                        Text("Unlock Aerix")
                            .fontWeight(.bold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white)
                            .foregroundColor(.black)
                            .cornerRadius(12)
                    }
                }
                .padding(.horizontal, 32)
                
                Spacer()
            }
        }
    }
    
    func verifyKey() {
        if keyInput.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == "aerix" || !keyInput.isEmpty {
            withAnimation { isUnlocked = true }
        } else {
            errorMessage = "Please enter a valid key."
        }
    }
}

struct SavedScript: Identifiable {
    let id = UUID()
    let title: String
    let category: String
    let code: String
}

struct AerixBrowserView: View {
    @State private var urlString = "https://example.com"
    @State private var customJS = "document.body.style.filter = 'invert(1)';"
    @State private var showHub = false
    @State private var selectedTab = 0
    @State private var webView = WKWebView()
    
    let scripts = [
        SavedScript(title: "Dark Mode Invert", category: "Visual", code: "document.body.style.filter = 'invert(1)';"),
        SavedScript(title: "Highlight All Links", category: "Utility", code: "document.querySelectorAll('a').forEach(a => a.style.outline = '2px solid cyan');"),
        SavedScript(title: "Unlock Text Selection", category: "Utility", code: "document.body.style.userSelect = 'auto';")
    ]
    
    var body: some View {
        ZStack(alignment: .top) {
            WebViewWrapper(webView: webView)
                .ignoresSafeArea(edges: .bottom)
            
            if showHub {
                VStack(spacing: 14) {
                    HStack {
                        TextField("https://...", text: $urlString)
                            .padding(8)
                            .background(Color(white: 0.15))
                            .cornerRadius(8)
                            .autocapitalization(.none)
                            .disableAutocorrection(true)
                        
                        Button("Go") { loadURL() }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Color.white)
                            .foregroundColor(.black)
                            .cornerRadius(8)
                            .fontWeight(.semibold)
                    }
                    
                    Picker("Section", selection: $selectedTab) {
                        Text("Script Library").tag(0)
                        Text("Executor").tag(1)
                    }
                    .pickerStyle(.segmented)
                    
                    if selectedTab == 0 {
                        ScrollView {
                            VStack(spacing: 8) {
                                ForEach(scripts) { item in
                                    HStack {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(item.title).font(.subheadline).fontWeight(.semibold)
                                            Text(item.category).font(.caption2).foregroundColor(.gray)
                                        }
                                        Spacer()
                                        Button("Execute") {
                                            runScript(item.code)
                                            withAnimation { showHub = false }
                                        }
                                        .font(.caption.bold())
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(Color.white)
                                        .foregroundColor(.black)
                                        .cornerRadius(6)
                                    }
                                    .padding(10)
                                    .background(Color(white: 0.14))
                                    .cornerRadius(10)
                                }
                            }
                        }
                        .frame(maxHeight: 220)
                    } else {
                        TextEditor(text: $customJS)
                            .font(.system(.caption, design: .monospaced))
                            .frame(height: 150)
                            .scrollContentBackground(.hidden)
                            .background(Color(white: 0.12))
                            .cornerRadius(10)
                        
                        Button("Execute Custom Script") {
                            runScript(customJS)
                            withAnimation { showHub = false }
                        }
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Color.white)
                        .foregroundColor(.black)
                        .cornerRadius(10)
                    }
                }
                .padding()
                .padding(.top, 44)
                .background(Color.black.opacity(0.92))
                .cornerRadius(20)
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.white.opacity(0.15)))
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
            
            Button(action: {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                    showHub.toggle()
                }
            }) {
                HStack(spacing: 6) {
                    Image(systemName: showHub ? "chevron.up" : "triangle")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                }
                .frame(width: 68, height: 28)
                .background(Color.black.opacity(0.88))
                .clipShape(Capsule())
                .overlay(Capsule().stroke(Color.white.opacity(0.25), lineWidth: 1))
                .shadow(color: .black.opacity(0.5), radius: 6, y: 3)
            }
            .padding(.top, 6)
        }
        .onAppear { loadURL() }
    }
    
    func loadURL() {
        let formatted = urlString.hasPrefix("http") ? urlString : "https://\(urlString)"
        if let url = URL(string: formatted) {
            webView.load(URLRequest(url: url))
        }
    }
    
    func runScript(_ js: String) {
        webView.evaluateJavaScript(js, completionHandler: nil)
    }
}

struct WebViewWrapper: UIViewRepresentable {
    let webView: WKWebView
    func makeUIView(context: Context) -> WKWebView { webView }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
}
