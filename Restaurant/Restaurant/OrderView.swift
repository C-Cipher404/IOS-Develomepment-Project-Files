//
//  OrderView.swift
//  Restaurant
//
//  Created by Cortney Anderson on 12/14/26.
//


import SwiftUI

struct OrderView: View {
    @Environment(OrderViewModel.self) private var order

    @State private var showingConfirmation = false
    @State private var showingThankYou = false
    @State private var showingError = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if order.orderItems.isEmpty {
                    ContentUnavailableView(
                        "Your order is empty",
                        systemImage: "bag"
                    )
                } else {
                    List {
                        ForEach(
                            Array(order.orderItems.enumerated()),
                            id: \.offset
                        ) { entry in
                            MenuItemRow(item: entry.element)
                        }
                        .onDelete(perform: order.deleteItems)
                    }
                }

                HStack {
                    Text("Total")
                        .font(.headline)

                    Spacer()

                    Text(order.total.formatted(.currency(code: "USD")))
                        .font(.headline)
                }
                .padding()
            }
            .navigationTitle("Your Order")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    EditButton()
                        .disabled(order.orderItems.isEmpty)
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("Submit") {
                        showingConfirmation = true
                    }
                    .disabled(
                        order.orderItems.isEmpty || order.isSubmitting
                    )
                }
            }
            .confirmationDialog(
                "Submit your order for \(order.total.formatted(.currency(code: "USD")))?",
                isPresented: $showingConfirmation,
                titleVisibility: .visible
            ) {
                Button("Submit") {
                    Task {
                        await order.submitOrder()

                        if order.prepTime != nil {
                            showingThankYou = true
                        } else if order.errorMessage != nil {
                            showingError = true
                        }
                    }
                }

                Button("Cancel", role: .cancel) { }
            }
            .sheet(isPresented: $showingThankYou) {
                NavigationStack {
                    VStack(spacing: 20) {
                        Text("Thank you for your order!")
                            .font(.title2)
                            .bold()

                        Text("Your wait time is about \(order.prepTime ?? 0) minutes.")
                            .multilineTextAlignment(.center)

                        Button("Dismiss") {
                            showingThankYou = false
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding()
                }
            }
            .alert(
                "Order Failed",
                isPresented: $showingError
            ) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(order.errorMessage ?? "Something went wrong.")
            }
        }
    }
}

private struct OrderPreviewContainer: View {
    @State private var order: OrderViewModel

    init(service: any MenuServiceProtocol) {
        _order = State(
            initialValue: OrderViewModel(
                menuService: service,
                orderItems: Array(
                    FakeMenuService.sampleItems.prefix(2)
                )
            )
        )
    }

    var body: some View {
        OrderView()
            .environment(order)
    }
}

#Preview("Order Success") {
    OrderPreviewContainer(service: FakeMenuService())
}

#Preview("Order Failure") {
    OrderPreviewContainer(service: FailingMenuService())
}
