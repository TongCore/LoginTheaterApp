import SwiftUI

@main
struct LoginTheaterApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

struct ContentView: View {
    @State private var account = ""
    @State private var password = ""
    @State private var showPassword = false
    @State private var celebrate = false
    @State private var hint = ""
    @FocusState private var focus: LoginTheaterFocus?

    private var greeting: String {
        switch Calendar.current.component(.hour, from: Date()) {
        case 5..<12: return "上午好"
        case 12..<18: return "下午好"
        default: return "晚上好"
        }
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.88, green: 0.96, blue: 0.93),
                    Color(red: 0.98, green: 0.97, blue: 0.93),
                    Color(red: 0.90, green: 0.88, blue: 0.98)
                ],
                startPoint: .topLeading, endPoint: .bottomTrailing
            ).ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 8) {
                    RoundedRectangle(cornerRadius: 7)
                        .fill(Color(red: 0.16, green: 0.62, blue: 0.52))
                        .frame(width: 28, height: 28)
                        .overlay(Text("灵").font(.subheadline.bold()).foregroundStyle(.white))
                    Text("灵可工作台").font(.headline)
                        .foregroundStyle(Color(red: 0.16, green: 0.18, blue: 0.22))
                }
                .padding(.top, 12)

                LoginTheaterView(focus: focus, celebrate: celebrate)
                    .padding(.top, 6)

                card
                    .padding(.top, 4)

                Spacer(minLength: 12)
                Text("小猫、机器人、云朵、橘子，本店四大员工")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 14)
        }
        .onTapGesture { focus = nil }
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(greeting).font(.title.bold())
            Text("登录后，先看今天最要紧的事")
                .font(.subheadline).foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 6) {
                Text("账号").font(.caption).foregroundStyle(.secondary)
                TextField("手机号", text: $account)
                    .keyboardType(.phonePad)
                    .textContentType(.telephoneNumber)
                    .focused($focus, equals: .account)
                    .padding(13)
                    .background(Color.white, in: .rect(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12)
                        .stroke(focus == .account
                                ? Color(red: 0.16, green: 0.62, blue: 0.52)
                                : Color.black.opacity(0.12)))
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("密码").font(.caption).foregroundStyle(.secondary)
                HStack {
                    Group {
                        if showPassword {
                            TextField("输入密码", text: $password)
                        } else {
                            SecureField("输入密码", text: $password)
                        }
                    }
                    .textContentType(.password)
                    .focused($focus, equals: .password)
                    Button(showPassword ? "隐藏" : "显示") { showPassword.toggle() }
                        .font(.subheadline).foregroundStyle(.secondary)
                }
                .padding(13)
                .background(Color.white, in: .rect(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12)
                    .stroke(focus == .password
                            ? Color(red: 0.16, green: 0.62, blue: 0.52)
                            : Color.black.opacity(0.12)))
            }

            Button {
                focus = nil
                if account.isEmpty || password.isEmpty {
                    hint = "先把账号和密码填上，他们都看着呢"
                } else {
                    hint = ""
                    celebrate = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 3) { celebrate = false }
                }
            } label: {
                Text(celebrate ? "欢迎回来" : "进入工作台")
                    .font(.headline).foregroundStyle(.white)
                    .frame(maxWidth: .infinity).padding(.vertical, 14)
                    .background(Color(red: 0.16, green: 0.62, blue: 0.52), in: .capsule)
            }

            if !hint.isEmpty {
                Text(hint).font(.caption)
                    .foregroundStyle(Color(red: 0.85, green: 0.25, blue: 0.2))
                    .frame(maxWidth: .infinity, alignment: .center)
            }

            Button("登不进去？") { hint = "检查一下账号密码，或者稍后再试" }
                .font(.caption).foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .center)
        }
        .padding(22)
        .background(Color.white.opacity(0.92), in: .rect(cornerRadius: 24))
        .shadow(color: .black.opacity(0.08), radius: 18, y: 8)
    }
}
