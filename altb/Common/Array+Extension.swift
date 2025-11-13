//
//  Array+Extension.swift
//  altb
//
//  Created by Money.mahesh on 25/02/23.
//

import Foundation

extension Array {
    subscript(safe index: Index) -> Element? {
        let isValidIndex = index >= 0 && index < count
        return isValidIndex ? self[index] : nil
    }
}
