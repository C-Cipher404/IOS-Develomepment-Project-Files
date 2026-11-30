//
//  ContentView.swift
//  Animations 1,2
//
//  Created by Cortney Anderson on 11/22/26.
//



import SwiftUI

enum CountdownStep {
    case waiting
    case three
    case two
    case one
    case go
}

struct ContentView: View {
    @State private var gameStarted = false
    @State private var isMuted = false
    @State private var countdownStep: CountdownStep = .waiting
    @State private var pulsing = false
    @State private var currentRun = 0

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.purple, .indigo, .black],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 25) {
                Spacer()

                Text("Countdown")
                    .font(.system(size: 45, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .offset(y: gameStarted ? -25 : 0)

                Image(systemName: "gamecontroller.fill")
                    .font(.system(size: 90))
                    .foregroundStyle(gameStarted ? .mint : .pink)
                    .scaleEffect(gameStarted ? 1.2 : 1.0)
                    .rotationEffect(.degrees(gameStarted ? 360 : 0))

                ZStack {
                    switch countdownStep {
                    case .waiting:
                        Text("Ready to Play?")
                            .font(.title2)
                            .foregroundStyle(.white)
                            .transition(.opacity)

                    case .three:
                        countdownNumber("3")

                    case .two:
                        countdownNumber("2")

                    case .one:
                        countdownNumber("1")

                    case .go:
                        Text("GO!")
                            .font(.system(
                                size: 100,
                                weight: .heavy,
                                design: .rounded
                            ))
                            .foregroundStyle(.mint)
                            .shadow(color: .mint, radius: 20)
                            .id("GO")
                            .transition(
                                .scale(scale: 0.2)
                                    .combined(with: .opacity)
                            )
                    }
                }
                .frame(height: 170)

                RoundedRectangle(cornerRadius: 10)
                    .fill(.mint)
                    .frame(
                        width: gameStarted ? 250 : 100,
                        height: 12
                    )

                Spacer()

                Button {
                    startCountdown()
                } label: {
                    Text("Start Game")
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                        .padding()
                        .frame(width: 220)
                        .background(.pink)
                        .clipShape(.capsule)
                }
                .scaleEffect(
                    gameStarted ? 1.0 : (pulsing ? 1.08 : 0.95)
                )
                .animation(
                    .easeInOut(duration: 0.9)
                        .repeatForever(autoreverses: true),
                    value: pulsing
                )
                .opacity(gameStarted ? 0.2 : 1.0)
                .disabled(gameStarted)

                Button {
                    resetGame()
                } label: {
                    Text("Back")
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                        .padding()
                        .frame(width: 220)
                        .background(.white.opacity(0.15))
                        .clipShape(.capsule)
                }

                HStack(spacing: 20) {
                    Image(systemName: "speaker.wave.2.fill")
                        .font(.system(size: 35))
                        .foregroundStyle(.white)
                        .opacity(isMuted ? 0.3 : 1.0)
                        .scaleEffect(isMuted ? 0.8 : 1.0)
                        .animation(
                            .easeInOut(duration: 0.4),
                            value: isMuted
                        )

                    Button("Sound") {
                        isMuted.toggle()
                    }
                    .font(.headline)
                    .foregroundStyle(.white)
                    .padding()
                    .background(.purple)
                    .clipShape(.capsule)
                }

                Spacer()
            }
            .padding()
        }
        .onAppear {
            pulsing = true
        }
    }

    private func countdownNumber(_ number: String) -> some View {
        Text(number)
            .font(.system(
                size: 110,
                weight: .heavy,
                design: .rounded
            ))
            .foregroundStyle(.white)
            .id(number)
            .transition(
                .asymmetric(
                    insertion: .scale(scale: 3)
                        .combined(with: .opacity),
                    removal: .opacity
                )
            )
    }

    private func startCountdown() {
        guard !gameStarted else { return }

        currentRun += 1
        let run = currentRun

        withAnimation(.easeOut(duration: 0.35)) {
            gameStarted = true
            countdownStep = .three
        }

        scheduleStep(.two, after: 0.85, delay: 0.15, run: run)
        scheduleStep(.one, after: 1.80, delay: 0.20, run: run)
        scheduleStep(.go, after: 2.75, delay: 0.25, run: run)
    }

    private func scheduleStep(
        _ step: CountdownStep,
        after seconds: Double,
        delay: Double,
        run: Int
    ) {
        DispatchQueue.main.asyncAfter(
            deadline: .now() + seconds
        ) {
            guard gameStarted && currentRun == run else {
                return
            }

            if step == .go {
                withAnimation(
                    .spring(
                        response: 0.5,
                        dampingFraction: 0.5
                    )
                    .delay(delay)
                ) {
                    countdownStep = step
                }
            } else {
                withAnimation(
                    .easeOut(duration: 0.35)
                        .delay(delay)
                ) {
                    countdownStep = step
                }
            }
        }
    }

    private func resetGame() {
        currentRun += 1

        withTransaction(Transaction(animation: nil)) {
            gameStarted = false
            countdownStep = .waiting
        }
    }
}

#Preview {
    ContentView()
}
