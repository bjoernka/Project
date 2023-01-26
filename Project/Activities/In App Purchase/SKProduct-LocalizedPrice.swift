//
//  SKProduct-LocalizedPrice.swift
//  Project
//
//  Created by Bjoern Kaczmarek on 26/1/2023.
//

import StoreKit

extension SKProduct {
    var localizedPrice: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = priceLocale
        return formatter.string(from: price)!
    }
}
