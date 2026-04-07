import SwiftUI

// Palette
private let skin   = Color(red: 0.95, green: 0.82, blue: 0.70)
private let coat   = Color(red: 0.20, green: 0.20, blue: 0.23)
private let lapel  = Color(red: 0.40, green: 0.36, blue: 0.32)

struct CharacterView: View {
    @State private var startTime: Date = .now

    var body: some View {
        TimelineView(.animation) { tl in
            let t = tl.date.timeIntervalSince(startTime)
            Canvas { ctx, size in
                draw(in: &ctx, size: size, t: t)
            }
        }
        .frame(width: 100, height: 155)
    }
}

// MARK: - Drawing

private func draw(in ctx: inout GraphicsContext, size: CGSize, t: Double) {
    let cx = size.width / 2

    // Slide in from the right over 0.35 s
    let slideRaw = min(1.0, t / 0.35)
    let slide    = 1 - pow(1 - slideRaw, 3)       // ease-out cubic
    let dx       = CGFloat(1 - slide) * (size.width + 30)

    ctx.translateBy(x: dx, y: 0)

    // Wave arm from t=0.4, 3 full oscillations
    let waving    = t > 0.4
    let waveAngle = waving ? sin((t - 0.4) * 7.0) * 0.50 : 0.12

    // Wink at t=1.8 for 0.3 s
    let winking = t > 1.8 && t < 2.1

    drawHat(ctx: &ctx, cx: cx)
    drawHead(ctx: &ctx, cx: cx, winking: winking)
    drawBody(ctx: &ctx, cx: cx)
    drawLeftArm(ctx: &ctx, cx: cx)
    drawRightArm(ctx: &ctx, cx: cx, waveAngle: waveAngle)
    drawLegs(ctx: &ctx, cx: cx)
}

private func drawHat(ctx: inout GraphicsContext, cx: CGFloat) {
    // Crown
    ctx.fill(Path(CGRect(x: cx - 14, y: 0, width: 28, height: 13)), with: .color(.black))
    // Brim
    ctx.fill(Path(CGRect(x: cx - 23, y: 11, width: 46, height: 7)), with: .color(.black))
}

private func drawHead(ctx: inout GraphicsContext, cx: CGFloat, winking: Bool) {
    // Head
    ctx.fill(Path(ellipseIn: CGRect(x: cx - 15, y: 18, width: 30, height: 27)), with: .color(skin))

    // Left eye (winks)
    let lh: CGFloat = winking ? 2 : 6
    ctx.fill(Path(ellipseIn: CGRect(x: cx - 10, y: 25, width: 6, height: lh)), with: .color(.black))

    // Right eye
    ctx.fill(Path(ellipseIn: CGRect(x: cx + 4, y: 25, width: 6, height: 6)), with: .color(.black))

    // Smile
    var smile = Path()
    smile.move(to: CGPoint(x: cx - 7, y: 37))
    smile.addQuadCurve(to: CGPoint(x: cx + 7, y: 37), control: CGPoint(x: cx, y: 43))
    ctx.stroke(smile, with: .color(.black), lineWidth: 2)
}

private func drawBody(ctx: inout GraphicsContext, cx: CGFloat) {
    // Coat body
    ctx.fill(Path(CGRect(x: cx - 18, y: 46, width: 36, height: 50)), with: .color(coat))

    // Left lapel
    var ll = Path()
    ll.move(to: CGPoint(x: cx - 18, y: 46))
    ll.addLine(to: CGPoint(x: cx,     y: 58))
    ll.addLine(to: CGPoint(x: cx,     y: 46))
    ctx.fill(ll, with: .color(lapel))

    // Right lapel
    var rl = Path()
    rl.move(to: CGPoint(x: cx + 18, y: 46))
    rl.addLine(to: CGPoint(x: cx,    y: 58))
    rl.addLine(to: CGPoint(x: cx,    y: 46))
    ctx.fill(rl, with: .color(lapel))
}

private func drawLeftArm(ctx: inout GraphicsContext, cx: CGFloat) {
    var arm = Path()
    arm.move(to: CGPoint(x: cx - 16, y: 54))
    arm.addLine(to: CGPoint(x: cx - 34, y: 80))
    ctx.stroke(arm, with: .color(coat), lineWidth: 9)

    // Left hand
    ctx.fill(Path(ellipseIn: CGRect(x: cx - 39, y: 76, width: 10, height: 10)), with: .color(skin))
}

private func drawRightArm(ctx: inout GraphicsContext, cx: CGFloat, waveAngle: Double) {
    // Base direction is straight up (-π/2); waveAngle sweeps it left/right
    let angle  = -Double.pi / 2 + waveAngle
    let length = 28.0
    let ex = cx + 16 + CGFloat(cos(angle) * length)
    let ey = 54      + CGFloat(sin(angle) * length)

    var arm = Path()
    arm.move(to: CGPoint(x: cx + 16, y: 54))
    arm.addLine(to: CGPoint(x: ex, y: ey))
    ctx.stroke(arm, with: .color(coat), lineWidth: 9)

    // Hand
    ctx.fill(Path(ellipseIn: CGRect(x: ex - 5, y: ey - 5, width: 10, height: 10)), with: .color(skin))
}

private func drawLegs(ctx: inout GraphicsContext, cx: CGFloat) {
    // Left leg
    var ll = Path()
    ll.move(to: CGPoint(x: cx - 7,  y: 95))
    ll.addLine(to: CGPoint(x: cx - 12, y: 132))
    ctx.stroke(ll, with: .color(coat), lineWidth: 9)

    // Right leg
    var rl = Path()
    rl.move(to: CGPoint(x: cx + 7,  y: 95))
    rl.addLine(to: CGPoint(x: cx + 12, y: 132))
    ctx.stroke(rl, with: .color(coat), lineWidth: 9)

    // Shoes
    ctx.fill(Path(ellipseIn: CGRect(x: cx - 22, y: 129, width: 18, height: 9)), with: .color(.black))
    ctx.fill(Path(ellipseIn: CGRect(x: cx +  4, y: 129, width: 18, height: 9)), with: .color(.black))
}
