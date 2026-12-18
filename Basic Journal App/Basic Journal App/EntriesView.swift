//
//  EntriesView.swift
//  Basic Journal App
//
//  Created by Cortney Anderson on 12/11/26.
//


import SwiftUI
import SwiftData

struct EntriesView: View {
    @Environment(\.modelContext) private var modelContext

    let journal: Journal

    @State private var showingAddEntry = false
    @State private var editingEntry: Entry?

    private var entries: [Entry] {
        journal.entries.sorted {
            $0.updatedAt > $1.updatedAt
        }
    }

    var body: some View {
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
        .navigationTitle(journal.title)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showingAddEntry = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddEntry) {
            AddEditEntryView(journal: journal)
        }
        .sheet(item: $editingEntry) { entry in
            AddEditEntryView(
                journal: journal,
                entry: entry
            )
        }
    }

    func deleteEntries(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(entries[index])
        }

        journal.updatedAt = Date()
        try? modelContext.save()
    }
}
