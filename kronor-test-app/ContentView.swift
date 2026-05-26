//
//  ContentView.swift
//  kronor-test-app
//
//  Created by Jose-JORO on 2023-01-03.
//

import SwiftUI
import Apollo
import KronorComponents

enum PaymentMethod: String, Identifiable {
    case unselected
    case swish
    case mobilepay
    case creditcard
    case paypal
    case vipps
    case bankTransfer
    case p24
    case fallback
    
    var id: PaymentMethod { self }
}

struct ContentView: View {

    @State var sessionToken: String?
    @State var payment: String?
    @State var paymentMethod = PaymentMethod.unselected

    private var configuration: ComponentConfiguration? {
        guard let sessionToken else {
            return nil
        }

        return .init(
            env: .sandbox,
            sessionToken: sessionToken,
            returnURL: URL(string: "io.kronortest://dummy")!
        )
    }

    private var paymentResultHandler: PaymentResultHandler {
        { @MainActor result in
            switch result {
            case .success(let paymentId):
                self.sessionToken = nil
                self.paymentMethod = .unselected
                payment = paymentId
            case .failure(let error):
                self.sessionToken = nil
                payment = "failed: \(error)"
            }
        }
    }

    var body: some View {
        VStack {
            Spacer()

            if sessionToken == nil {
                StartSession(sessionToken: $sessionToken) {
                    payment = nil
                }
            }
            
            if let payment {
                Spacer()
                Text("previous payment: \(payment)")
            }
            
            if sessionToken != nil && paymentMethod == .unselected {
                Picker("Payment Method", selection: $paymentMethod, content: {
                    Text("Select Payment method").tag(PaymentMethod.unselected)
                    Text("Swish").tag(PaymentMethod.swish)
                    Text("MobilePay").tag(PaymentMethod.mobilepay)
                    Text("Credit Card").tag(PaymentMethod.creditcard)
                    Text("PayPal").tag(PaymentMethod.paypal)
                    Text("Vipps").tag(PaymentMethod.vipps)
                    Text("BankTransfer").tag(PaymentMethod.bankTransfer)
                    Text("P24").tag(PaymentMethod.p24)
                    Text("Fallback (Swish)").tag(PaymentMethod.fallback)
                })
            }

            if let configuration {
                switch paymentMethod {
                case .unselected:
                    Text("select method to continue")
                        .padding(.vertical)
                case .swish:
                    SwishComponent(
                        configuration: configuration,
                        paymentResultHandler: paymentResultHandler
                    )
                case .mobilepay:
                    MobilePayComponent(
                        configuration: configuration,
                        paymentResultHandler: paymentResultHandler
                    )
                case .creditcard:
                    CreditCardComponent(
                        configuration: configuration,
                        paymentResultHandler: paymentResultHandler
                    )
                case .paypal:
                    PayPalComponent(
                        configuration: configuration,
                        paymentResultHandler: paymentResultHandler
                    )
                case .vipps:
                    VippsComponent(
                        configuration: configuration,
                        paymentResultHandler: paymentResultHandler
                    )
                case .bankTransfer:
                    TrustlyComponent(
                        configuration: configuration,
                        paymentResultHandler: paymentResultHandler
                    )
                case .p24:
                    P24Component(
                        configuration: configuration,
                        paymentResultHandler: paymentResultHandler
                    )
                case .fallback:
                    FallbackComponent(
                        configuration: configuration,
                        paymentMethodName: "swish",
                        paymentResultHandler: paymentResultHandler
                    )
                }
            }
            
            Spacer()
        }
        .padding()
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}

struct APIError: Error {
    var errors : [GraphQLError]
    var extensions : [String: any Hashable & Sendable]
}
