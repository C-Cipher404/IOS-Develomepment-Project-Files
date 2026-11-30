//
//  ContentView.swift
//  Animations 4
//
//  Created by Cortney Anderson on 11/22/26.
//


import SwiftUI

struct ContentView: View {
    @State private var likes = 0
    @State private var moved = false
    @Namespace private var heartSpace

    var body: some View {
        VStack(spacing: 30) {
            Text("Heart Reactions 💗")
                .font(.largeTitle.bold())

            Text("Tap the heart!")
                .font(.title3)

            Button {
                // Day 1: withAnimation animates changes when tapped.
                // Day 2: spring makes the heart bounce as it moves.
                withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                    moved.toggle()
                    likes += 1
                }
            } label: {
                HStack {
                    if !moved {
                        movingHeart
                    }

                    Spacer()

                    if moved {
                        movingHeart
                    }
                }
                .frame(width: 260, height: 120)
                .padding()
                .background(.pink.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            HStack(spacing: 15) {
                Image(systemName: "heart.fill")
                    .font(.title)
                    .foregroundStyle(.pink)
                    // Day 4: symbolEffect bounces the heart when likes change.
                    .symbolEffect(.bounce, value: likes)

                Text("Likes: ")

                Text("\(likes)")
                    // Day 4: numericText smoothly changes the number.
                    .contentTransition(.numericText())
            }
            .font(.title.bold())
        }
        .padding()
    }

    private var movingHeart: some View {
        Image(systemName: "heart.fill")
            .font(.system(size: 70))
            .foregroundStyle(.pink)
            // Day 3: matchedGeometryEffect moves the heart between positions.
            .matchedGeometryEffect(id: "heart", in: heartSpace)
    }
}

#Preview {
    ContentView()
}
