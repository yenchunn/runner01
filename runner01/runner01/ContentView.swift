import SwiftUI

struct Obstacle: Identifiable {
    let id = UUID()
    var x: CGFloat
    var width: CGFloat
    var height: CGFloat
}

struct ContentView: View {
    @State private var playerY: CGFloat = 0
    @State private var velocityY: CGFloat = 0
    @State private var isGameRunning = false
    @State private var isGameOver = false

    @State private var obstacles: [Obstacle] = []
    @State private var spawnTimer: CGFloat = 0

    @State private var score: Int = 0
    @State private var highScore: Int = 0
    @State private var elapsedTime: CGFloat = 0

    private let gravity: CGFloat = 2200
    private let jumpVelocity: CGFloat = 780

    private let playerSize = CGSize(width: 36, height: 36)
    private let groundHeight: CGFloat = 90

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let height = geo.size.height
            let groundTop = height - groundHeight
            let playerX: CGFloat = 70

            ZStack {
                LinearGradient(
                    colors: [Color(red: 0.09, green: 0.12, blue: 0.33), Color(red: 0.33, green: 0.18, blue: 0.52), Color(red: 0.86, green: 0.45, blue: 0.47)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                Circle()
                    .fill(Color.white.opacity(0.22))
                    .frame(width: 140, height: 140)
                    .position(x: width - 60, y: 90)

                ForEach(0..<16, id: \.self) { i in
                    Circle()
                        .fill(Color.yellow.opacity(i.isMultiple(of: 2) ? 0.9 : 0.55))
                        .frame(width: i.isMultiple(of: 2) ? 4 : 3, height: i.isMultiple(of: 2) ? 4 : 3)
                        .position(
                            x: CGFloat((i * 59) % Int(max(width - 20, 20))) + 10,
                            y: CGFloat(30 + (i * 37) % 180)
                        )
                }

                ForEach(obstacles) { obstacle in
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color(red: 0.48, green: 0.25, blue: 0.62))
                        .overlay(
                            RoundedRectangle(cornerRadius: 6)
                                .stroke(Color(red: 0.97, green: 0.84, blue: 0.47), lineWidth: 2)
                        )
                        .frame(width: obstacle.width, height: obstacle.height)
                        .position(
                            x: obstacle.x + obstacle.width / 2,
                            y: groundTop - obstacle.height / 2
                        )
                }

                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [Color(red: 0.16, green: 0.49, blue: 0.28), Color(red: 0.09, green: 0.32, blue: 0.18)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(height: groundHeight)
                    .position(x: width / 2, y: height - groundHeight / 2)

                ZStack {
                    Circle()
                        .fill(Color(red: 1.0, green: 0.9, blue: 0.8))
                        .frame(width: 16, height: 16)
                        .offset(y: -13)

                    RoundedRectangle(cornerRadius: 7)
                        .fill(Color(red: 0.07, green: 0.22, blue: 0.55))
                        .frame(width: 24, height: 20)
                        .overlay(
                            Circle()
                                .fill(Color(red: 0.15, green: 0.45, blue: 0.88))
                                .frame(width: 10, height: 10)
                                .overlay(
                                    Text("🌍")
                                        .font(.system(size: 8))
                                )
                        )
                        .offset(y: 2)

                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white.opacity(0.95))
                        .frame(width: 7, height: 10)
                        .offset(x: -5, y: 15)

                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white.opacity(0.95))
                        .frame(width: 7, height: 10)
                        .offset(x: 5, y: 15)
                }
                .frame(width: playerSize.width, height: playerSize.height)
                .shadow(color: .black.opacity(0.2), radius: 3, x: 0, y: 1)
                .position(
                    x: playerX,
                    y: groundTop - playerSize.height / 2 - playerY
                )

                if isGameOver {
                    Color.black.opacity(0.3)
                        .ignoresSafeArea()
                }

                VStack {
                    HStack {
                        Text("Score: \(score)")
                        Spacer()
                        Text("Best: \(highScore)")
                    }
                    .font(.headline)
                    .foregroundStyle(Color(red: 0.27, green: 0.14, blue: 0.35))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color(red: 1.0, green: 0.93, blue: 0.67).opacity(0.95), in: Capsule())
                    .overlay(
                        Capsule().stroke(Color(red: 0.92, green: 0.67, blue: 0.23), lineWidth: 2)
                    )
                    .padding(.horizontal)
                    .padding(.top, 12)

                    Spacer()

                    if !isGameRunning && !isGameOver {
                        VStack(spacing: 12) {
                            Text("跑酷挑戰")
                                .font(.largeTitle.bold())
                                .foregroundStyle(.white)
                            Text("點擊下方按鈕開始，遊戲中點擊畫面跳躍")
                                .font(.subheadline)
                                .foregroundStyle(.white.opacity(0.95))
                            Button("開始遊戲") {
                                startGame()
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(Color(red: 0.97, green: 0.64, blue: 0.28))
                            .font(.headline)
                        }
                        .padding(20)
                        .background(Color(red: 0.22, green: 0.13, blue: 0.31).opacity(0.82), in: RoundedRectangle(cornerRadius: 16))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color(red: 0.99, green: 0.82, blue: 0.41), lineWidth: 2)
                        )
                    }

                    if isGameOver {
                        VStack(spacing: 10) {
                            Text("遊戲結束")
                                .font(.title.bold())
                                .foregroundStyle(.white)
                            Text("本次分數：\(score)")
                                .font(.headline)
                                .foregroundStyle(.white)
                            Button("重新開始") {
                                startGame()
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(Color(red: 0.96, green: 0.44, blue: 0.35))
                        }
                        .padding(16)
                        .background(Color(red: 0.18, green: 0.1, blue: 0.28).opacity(0.9), in: RoundedRectangle(cornerRadius: 16))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color(red: 0.99, green: 0.82, blue: 0.41), lineWidth: 2)
                        )
                        .padding(.bottom, 30)
                    }
                }

            }
            .contentShape(Rectangle())
            .onTapGesture {
                if isGameOver {
                    return
                } else if !isGameRunning {
                    return
                } else {
                    jump()
                }
            }
            .task(id: isGameRunning) {
                guard isGameRunning else { return }

                let dt: CGFloat = 1.0 / 60.0
                while isGameRunning {
                    await MainActor.run {
                        updateGame(dt: dt, sceneWidth: width, groundTop: groundTop, playerX: playerX)
                    }
                    try? await Task.sleep(for: .milliseconds(16))
                }
            }
        }
    }

    private func startGame() {
        playerY = 0
        velocityY = 0
        obstacles = []
        spawnTimer = 1.2
        score = 0
        elapsedTime = 0
        isGameOver = false
        isGameRunning = true

        highScore = max(highScore, score)
    }

    private func jump() {
        // 只允許在地面起跳
        if playerY <= 0.5 {
            velocityY = jumpVelocity
        }
    }

    private func updateGame(dt: CGFloat, sceneWidth: CGFloat, groundTop: CGFloat, playerX: CGFloat) {
        elapsedTime += dt
        velocityY -= gravity * dt
        playerY += velocityY * dt

        if playerY < 0 {
            playerY = 0
            velocityY = 0
        }

        let speed = 240 + CGFloat(score) * 0.45
        for i in obstacles.indices {
            obstacles[i].x -= speed * dt
        }
        obstacles.removeAll { $0.x + $0.width < 0 }

        spawnTimer -= dt
        if spawnTimer <= 0 {
            spawnObstacle(sceneWidth: sceneWidth)
            spawnTimer = CGFloat.random(in: 0.9...1.6)
        }

        score += 1

        let playerRect = CGRect(
            x: playerX - playerSize.width / 2,
            y: groundTop - playerSize.height - playerY,
            width: playerSize.width,
            height: playerSize.height
        )

        let didCollide = obstacles.contains { obstacle in
            let obstacleRect = CGRect(
                x: obstacle.x,
                y: groundTop - obstacle.height,
                width: obstacle.width,
                height: obstacle.height
            )
            return playerRect.intersects(obstacleRect)
        }

        if didCollide && elapsedTime > 0.8 {
            isGameRunning = false
            isGameOver = true
            highScore = max(highScore, score)
        }
    }

    private func spawnObstacle(sceneWidth: CGFloat) {
        obstacles.append(
            Obstacle(
                x: sceneWidth + CGFloat.random(in: 0...120),
                width: CGFloat.random(in: 24...44),
                height: CGFloat.random(in: 45...85)
            )
        )
    }
}

#Preview {
    ContentView()
}
