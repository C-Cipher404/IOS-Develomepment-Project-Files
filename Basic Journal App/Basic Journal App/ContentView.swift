//
//  ContentView.swift
//  Basic Journal App
//
//  Created by Cortney Anderson on 12/8/26.
//


import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \Entry.updatedAt, order: .reverse)
    private var entries: [Entry]

    @State private var showingAdd = false
    @State private var editingEntry: Entry?

    var body: some View {
        NavigationStack {
            List {
                ForEach(entries) { entry in
                    Button {
                        editingEntry = entry
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(entry.title)
                                .font(.headline)
                                .foregroundStyle(.primary)

                            Text(entry.updatedAt, style: .relative)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                }
                .onDelete(perform: deleteEntries)
            }
            .navigationTitle("My Journal")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAdd = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAdd) {
                AddEditEntryView()
            }
            .sheet(item: $editingEntry) { entry in
                AddEditEntryView(entry: entry)
            }
        }
    }

    func deleteEntries(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(entries[index])
        }

        try? modelContext.save()
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Entry.self, inMemory: true)
}
