//
//  AddExpenseView.swift
//  CoreDataExpense
//
//  Created by Arvind Kumar on 26/11/25.
//

import SwiftUI
import CoreData

struct AddExpenseView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) var dismiss

    @State private var name = ""
    @State private var amount = 0.0
    @State private var type = "Personal"
    // 1. New State for date
    @State private var date = Date()
    
    let types = ["Food", "Transport", "Personal", "Business"]

    var body: some View {
        NavigationStack {
            Form {
                TextField("Name (e.g. Burger)", text: $name)
                
                TextField("Amount", value: $amount, format: .currency(code: "INR"))
                    .keyboardType(.decimalPad)
                
                Picker("Category", selection: $type) {
                    ForEach(types, id: \.self) {
                        Text($0)
                    }
                }
                
                // 2. The Date Picker
                DatePicker("Date", selection: $date, displayedComponents: [.date])
            }
            .navigationTitle("New Expense")
            .toolbar {
                Button("Save") {
                    let newExpense = Expense(context: viewContext)
                    newExpense.name = name
                    newExpense.amount = amount
                    newExpense.type = type
                    // 3. Save the SELECTED date, not the current date
                    newExpense.date = date

                    do {
                        try viewContext.save()
                        dismiss()
                    } catch {
                        print("Error saving: \(error.localizedDescription)")
                    }
                }
            }
        }
    }
}
