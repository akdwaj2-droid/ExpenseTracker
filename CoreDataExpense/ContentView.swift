//
//  ContentView.swift
//  CoreDataExpense
//
//  Created by Arvind Kumar on 26/11/25.
//



import SwiftUI
import CoreData
import Charts

struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @State private var showingAddScreen = false
    
    // FETCH REQUEST: Gets all data, sorted by date
    @FetchRequest(
        sortDescriptors: [SortDescriptor(\.date, order: .reverse)],
        animation: .default)
    private var expenses: FetchedResults<Expense>

    var body: some View {
        NavigationStack {
            VStack {
                
                // MARK: - The Pie Chart (All Time)
                if !expenses.isEmpty {
                    Chart {
                        ForEach(groupedExpenses, id: \.type) { category in
                            SectorMark(
                                angle: .value("Amount", category.total),
                                innerRadius: .ratio(0.5),
                                angularInset: 1.5
                            )
                            .foregroundStyle(by: .value("Type", category.type))
                        }
                    }
                    .frame(height: 200)
                    .padding()
                }
                
                // MARK: - The List (All Time)
                List {
                    ForEach(expenses) { expense in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(expense.name ?? "Unknown")
                                    .font(.headline)
                                Text(expense.type ?? "General")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                // Optional: Show the date below the type
                                Text(expense.date ?? Date(), style: .date)
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(expense.amount, format: .currency(code: "INR"))
                                .bold()
                        }
                    }
                    .onDelete(perform: deleteItems)
                }
            }
            .navigationTitle("Money Manager")
            .toolbar {
                Button {
                    showingAddScreen = true
                } label: {
                    Image(systemName: "plus")
                }
            }
            .sheet(isPresented: $showingAddScreen) {
                AddExpenseView()
            }
        }
    }
    
    // Logic: Group ALL expenses by category
    var groupedExpenses: [(type: String, total: Double)] {
        let grouped = Dictionary(grouping: expenses, by: { $0.type ?? "Other" })
        return grouped.map { (key, value) in
            (type: key, total: value.reduce(0) { $0 + $1.amount })
        }
    }

    // Logic: Delete from the main list
    private func deleteItems(offsets: IndexSet) {
        withAnimation {
            offsets.map { expenses[$0] }.forEach(viewContext.delete)
            try? viewContext.save()
        }
    }
}

#Preview {
    ContentView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
