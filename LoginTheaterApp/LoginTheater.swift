import SwiftUI

/// 登录页小剧场：小猫、机器人、云朵、橘子四个自创小员工演戏。
enum LoginTheaterFocus: Hashable { case account, password }

struct LoginTheaterView: View {
    var focus: LoginTheaterFocus?
    var celebrate: Bool = false

    private enum Scene { case greet, peek, lookLeft, reach, slap, laugh, celebrate }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 16)
            let scene: Scene = celebrate ? .celebrate
                : focus == .account ? .peek
                : focus == .password ? .reach
                : sceneAt(t)
            let peek = scene == .peek ? smooth(phase(t, 2, 3.2, focus != nil)) : 0
            let arm = scene == .reach ? smooth(phase(t, 10, 11, focus != nil)) : 0
            stage(scene: scene, peek: peek, arm: arm, t: t)
        }
        .frame(height: 196)
        .accessibilityHidden(true)
    }

    private func sceneAt(_ t: Double) -> Scene {
        switch t {
        case ..<2: return .greet
        case ..<8: return .peek
        case ..<10: return .lookLeft
        case ..<12.5: return .reach
        case ..<13.5: return .slap
        default: return .laugh
        }
    }

    private func phase(_ t: Double, _ start: Double, _ end: Double, _ forced: Bool) -> Double {
        if forced { return 1 }
        return min(max((t - start) / (end - start), 0), 1)
    }

    private func smooth(_ x: Double) -> Double { x * x * (3 - 2 * x) }

    private func bubbleText(_ scene: Scene) -> String {
        switch scene {
        case .greet: return "小猫：喵，来啦，等你好久了"
        case .peek: return "小猫：我就瞄一眼账号……"
        case .lookLeft: return "哎，那边是什么？"
        case .reach: return "机器人：扫描密码中……"
        case .slap: return "云朵：手往哪儿伸！"
        case .laugh: return "橘子：哈哈哈哈，活该！"
        case .celebrate: return "欢迎回来！"
        }
    }

    private func stage(scene: Scene, peek: Double, arm: Double, t: Double) -> some View {
        GeometryReader { geo in
            let w = geo.size.width
            let ground = geo.size.height - 8
            let bounce = scene == .celebrate ? abs(sin(t * 6)) * 10 : 0
            ZStack(alignment: .topLeading) {
                Text(bubbleText(scene))
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Color(red: 0.16, green: 0.18, blue: 0.22))
                    .padding(.horizontal, 10).padding(.vertical, 6)
                    .background(Color.white, in: .capsule)
                    .shadow(color: .black.opacity(0.06), radius: 4, y: 2)
                    .offset(x: 2, y: 0)
                Ellipse().fill(Color.black.opacity(0.07))
                    .frame(width: w * 0.76, height: 10)
                    .position(x: w * 0.46, y: ground)
                orange(scene: scene).offset(y: -bounce)
                    .position(x: w * 0.13, y: ground - 28)
                cat(scene: scene, peek: peek, width: w).offset(y: -bounce)
                    .position(x: w * 0.36, y: ground - 34)
                robot(scene: scene, arm: arm, width: w).offset(y: -bounce)
                    .position(x: w * 0.60, y: ground - 34)
                cloud(scene: scene).offset(y: -bounce)
                    .position(x: w * 0.84, y: ground - 86)
            }
        }
    }

    private func eye(lookLeft: Bool, closed: Bool) -> some View {
        Group {
            if closed {
                Capsule().fill(Color.black.opacity(0.8)).frame(width: 9, height: 2.5)
            } else {
                ZStack {
                    Circle().fill(Color.white).frame(width: 11, height: 11)
                    Circle().fill(Color.black).frame(width: 5, height: 5)
                        .offset(x: lookLeft ? -2.5 : 1.5, y: 0.5)
                }
            }
        }
    }

    // 小猫：探头偷看账号
    private func cat(scene: Scene, peek: Double, width: CGFloat) -> some View {
        let lean = CGFloat(peek) * width * 0.20
        let fur = Color(red: 0.98, green: 0.80, blue: 0.55)
        return ZStack {
            if peek > 0.02 {
                Path { p in
                    p.move(to: CGPoint(x: 0, y: 24))
                    p.addQuadCurve(to: CGPoint(x: lean, y: -32),
                                   control: CGPoint(x: lean * 0.2, y: -48))
                }
                .stroke(fur, style: StrokeStyle(lineWidth: 28, lineCap: .round))
            }
            ZStack {
                // 尾巴
                Path { p in
                    p.move(to: CGPoint(x: -20, y: 30))
                    p.addQuadCurve(to: CGPoint(x: -38, y: -6),
                                   control: CGPoint(x: -44, y: 22))
                }
                .stroke(fur, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                Ellipse().fill(fur).frame(width: 46, height: 50).offset(y: 14)
                Ellipse().fill(Color.white.opacity(0.85)).frame(width: 26, height: 32).offset(y: 20)
                // 耳朵
                HStack(spacing: 24) {
                    Path { p in
                        p.move(to: CGPoint(x: -10, y: 6)); p.addLine(to: CGPoint(x: 0, y: -14))
                        p.addLine(to: CGPoint(x: 10, y: 6)); p.closeSubpath()
                    }.fill(fur)
                    Path { p in
                        p.move(to: CGPoint(x: -10, y: 6)); p.addLine(to: CGPoint(x: 0, y: -14))
                        p.addLine(to: CGPoint(x: 10, y: 6)); p.closeSubpath()
                    }.fill(fur)
                }.offset(y: -30)
                Circle().fill(fur).frame(width: 46, height: 46).offset(y: -14)
                // 条纹
                HStack(spacing: 6) {
                    ForEach(0..<3, id: \.self) { _ in
                        Capsule().fill(Color(red: 0.85, green: 0.55, blue: 0.25))
                            .frame(width: 3, height: 9)
                    }
                }.offset(y: -32)
                HStack(spacing: 13) {
                    eye(lookLeft: scene == .lookLeft, closed: false)
                    eye(lookLeft: scene == .lookLeft, closed: false)
                }.offset(y: -18)
                Ellipse().fill(Color.pink).frame(width: 7, height: 5).offset(y: -9)
                Capsule().fill(Color.black.opacity(0.65)).frame(width: 10, height: 2.5).offset(y: -3)
                // 胡须
                HStack(spacing: 34) {
                    Capsule().fill(Color.black.opacity(0.35)).frame(width: 16, height: 1.5)
                    Capsule().fill(Color.black.opacity(0.35)).frame(width: 16, height: 1.5)
                }.offset(y: -7)
            }
            .offset(x: lean, y: peek > 0.02 ? -32 : 0)
            HStack(spacing: 18) {
                Ellipse().fill(fur).frame(width: 16, height: 9)
                Ellipse().fill(fur).frame(width: 16, height: 9)
            }.offset(y: 40)
        }
        .frame(width: 56, height: 86)
    }

    // 小机器人：伸缩臂伸进密码框
    private func robot(scene: Scene, arm: Double, width: CGFloat) -> some View {
        let flat = scene == .slap
        let metal = Color(red: 0.62, green: 0.72, blue: 0.82)
        return ZStack {
            if arm > 0.02 {
                Path { p in
                    p.move(to: CGPoint(x: 24, y: 10))
                    p.addQuadCurve(to: CGPoint(x: 24 + CGFloat(arm) * width * 0.15,
                                               y: 10 + CGFloat(arm) * 92),
                                   control: CGPoint(x: 24 + CGFloat(arm) * width * 0.20, y: 28))
                }
                .stroke(metal, style: StrokeStyle(lineWidth: 9, lineCap: .round))
                // 夹爪
                Circle().fill(Color(red: 0.35, green: 0.45, blue: 0.58))
                    .frame(width: 14, height: 14)
                    .offset(x: 24 + CGFloat(arm) * width * 0.15, y: 10 + CGFloat(arm) * 92)
            }
            ZStack {
                // 天线
                VStack(spacing: 0) {
                    Circle().fill(Color(red: 0.95, green: 0.45, blue: 0.35)).frame(width: 10, height: 10)
                    Rectangle().fill(metal).frame(width: 3, height: 12)
                }.offset(y: -46)
                RoundedRectangle(cornerRadius: 14).fill(metal)
                    .frame(width: 48, height: 42).offset(y: -16)
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color(red: 0.13, green: 0.20, blue: 0.28))
                    .frame(width: 38, height: 30).offset(y: -16)
                HStack(spacing: 12) {
                    Circle().fill(flat ? Color.red : Color(red: 0.45, green: 0.95, blue: 0.85))
                        .frame(width: 9, height: 9)
                    Circle().fill(flat ? Color.red : Color(red: 0.45, green: 0.95, blue: 0.85))
                        .frame(width: 9, height: 9)
                }.offset(y: -20)
                Capsule().fill(Color(red: 0.45, green: 0.95, blue: 0.85))
                    .frame(width: flat ? 8 : 14, height: 3).offset(y: -9)
                RoundedRectangle(cornerRadius: 9).fill(metal)
                    .frame(width: 42, height: 34).offset(y: 22)
                Circle().fill(Color(red: 0.45, green: 0.85, blue: 0.70))
                    .frame(width: 12, height: 12).offset(y: 20)
            }
            .scaleEffect(y: flat ? 0.8 : 1)
            HStack(spacing: 18) {
                RoundedRectangle(cornerRadius: 3).fill(metal).frame(width: 16, height: 8)
                RoundedRectangle(cornerRadius: 3).fill(metal).frame(width: 16, height: 8)
            }.offset(y: 42)
            if scene == .slap {
                Text("啪").font(.headline.bold()).foregroundStyle(.white)
                    .padding(7)
                    .background(Color(red: 0.85, green: 0.25, blue: 0.2), in: .circle)
                    .offset(x: 38, y: -40)
            }
        }
        .frame(width: 54, height: 90)
    }

    // 小橘子：负责大笑
    private func orange(scene: Scene) -> some View {
        ZStack {
            // 叶子
            Ellipse().fill(Color(red: 0.35, green: 0.72, blue: 0.38))
                .frame(width: 22, height: 11)
                .rotationEffect(.degrees(-24)).offset(x: 8, y: -30)
            Rectangle().fill(Color(red: 0.45, green: 0.32, blue: 0.18))
                .frame(width: 4, height: 10).offset(y: -26)
            Circle().fill(Color(red: 0.98, green: 0.58, blue: 0.16))
                .frame(width: 48, height: 48)
            HStack(spacing: 12) {
                eye(lookLeft: scene == .lookLeft, closed: scene == .laugh)
                eye(lookLeft: scene == .lookLeft, closed: scene == .laugh)
            }.offset(y: -6)
            if scene == .laugh || scene == .celebrate {
                RoundedRectangle(cornerRadius: 5)
                    .fill(Color(red: 0.5, green: 0.2, blue: 0.1))
                    .frame(width: 19, height: 13).offset(y: 10)
            } else {
                Capsule().fill(Color.black.opacity(0.65)).frame(width: 11, height: 2.5).offset(y: 9)
            }
            HStack(spacing: 30) {
                Circle().fill(Color.pink.opacity(0.5)).frame(width: 9, height: 9)
                Circle().fill(Color.pink.opacity(0.5)).frame(width: 9, height: 9)
            }.offset(y: 3)
            HStack(spacing: 16) {
                Ellipse().fill(Color(red: 0.9, green: 0.5, blue: 0.12)).frame(width: 15, height: 8)
                Ellipse().fill(Color(red: 0.9, green: 0.5, blue: 0.12)).frame(width: 15, height: 8)
            }.offset(y: 28)
        }
        .frame(width: 52, height: 74)
    }

    // 小云朵：吊在细线上，负责拍手
    private func cloud(scene: Scene) -> some View {
        VStack(spacing: 0) {
            Rectangle().fill(Color.black.opacity(0.3)).frame(width: 1, height: 44)
            ZStack {
                HStack(spacing: -12) {
                    Circle().fill(Color.white).frame(width: 30, height: 30).offset(y: 4)
                    Circle().fill(Color.white).frame(width: 38, height: 38).offset(y: -4)
                    Circle().fill(Color.white).frame(width: 30, height: 30).offset(y: 4)
                }
                .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
                HStack(spacing: 11) {
                    eye(lookLeft: scene == .lookLeft, closed: false)
                    eye(lookLeft: scene == .lookLeft, closed: false)
                }.offset(y: -2)
                Capsule().fill(Color.black.opacity(0.65)).frame(width: 10, height: 2.5).offset(y: 8)
                HStack(spacing: 30) {
                    Circle().fill(Color.pink.opacity(0.45)).frame(width: 8, height: 8)
                    Circle().fill(Color.pink.opacity(0.45)).frame(width: 8, height: 8)
                }.offset(y: 5)
                if scene == .slap {
                    // 拍下的小手 + 雨点
                    Circle().fill(Color.white).frame(width: 16, height: 16)
                        .shadow(color: .black.opacity(0.1), radius: 3, y: 2)
                        .offset(x: -30, y: 22)
                    HStack(spacing: 8) {
                        ForEach(0..<3, id: \.self) { _ in
                            Capsule().fill(Color(red: 0.45, green: 0.7, blue: 0.95))
                                .frame(width: 3, height: 9)
                        }
                    }.offset(y: 26)
                }
            }
        }
        .offset(y: scene == .slap ? 16 : 0)
    }
}
