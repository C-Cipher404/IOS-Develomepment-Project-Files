//
//  AddPlayerScreen.swift
//  Course 4 Final Project — Games Tracker
//
//  Created by Cortney Anderson on 11/23/26.
//


import SwiftUI

struct AddPlayerScreen: View {
    @Environment(\.dismiss) private var dismiss

    var onSave: (GamePlayer) -> Void

    @State private var playerName = ""
    @State private var selectedIcon = "person.crop.circle.fill"
    @Namespace private var iconAnimation

    private let icons = [
        "person.crop.circle.fill",
        "star.fill",
        "gamecontroller.fill",
        "flame.fill"
    ]

    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var body: some View {
        Form {
            Section("Player Name") {
                TextField("Enter player name", text: $playerName)
            }

            Section("Choose an Icon") {
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(icons, id: \.self) { icon in
                        Button {
                            withAnimation(
                                .spring(
                                    response: 0.35,
                                    dampingFraction: 0.75
                                )
                            ) {
                                selectedIcon = icon
                            }
                        } label: {
                            ZStack {
                                if selectedIcon == icon {
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(Color.blue.opacity(0.15))
                                        .matchedGeometryEffect(
                                            id: "selected",
                                            in: iconAnimation
                                        )
                                }

                                Image(systemName: icon)
                                    .font(.title)
                                    .foregroundStyle(
                                        selectedIcon == icon
                                            ? Color.blue
                                            : Color.primary
                                    )
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 60)
                            .overlay {
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(
                                        selectedIcon == icon
                                            ? Color.blue
                                            : Color.gray.opacity(0.3),
                                        lineWidth: selectedIcon == icon ? 2 : 1
                                    )
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 8)
            }

            Section {
                Button("Save Player") {
                    let player = GamePlayer(
                        name: playerName.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        ),
                        icon: selectedIcon
                    )

                    onSave(player)
                    dismiss()
                }
                .buttonStyle(GameButtonStyle())
                .disabled(
                    playerName.trimmingCharacters(
                        in: .whitespacesAndNewlines
                    ).isEmpty
                )
            }
        }
        .navigationTitle("Add Player")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Cancel") {
                    dismiss()
                }
            }
        }
    }
}
