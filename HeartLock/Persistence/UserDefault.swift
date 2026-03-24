//
//  UserDefault.swift
//  HeartLock
//
//  Property wrapper for type-safe UserDefaults access with Codable support.
//

import Foundation
import Combine

/// A property wrapper that reads and writes a `Codable` value to `UserDefaults`.
///
/// Supports optional types transparently. When the stored value is absent,
/// the provided `defaultValue` is returned instead.
@propertyWrapper
struct UserDefault<T: Codable> {

    let key: String
    let defaultValue: T
    let store: UserDefaults

    init(key: String, defaultValue: T, store: UserDefaults = .standard) {
        self.key = key
        self.defaultValue = defaultValue
        self.store = store
    }

    var wrappedValue: T {
        get {
            guard let data = store.data(forKey: key) else {
                return defaultValue
            }
            do {
                let decoded = try JSONDecoder().decode(T.self, from: data)
                return decoded
            } catch {
                return defaultValue
            }
        }
        set {
            if let optional = newValue as? AnyOptional, optional.isNil {
                store.removeObject(forKey: key)
            } else {
                do {
                    let data = try JSONEncoder().encode(newValue)
                    store.set(data, forKey: key)
                } catch {
                    assertionFailure("UserDefault: failed to encode \(T.self) for key \"\(key)\": \(error)")
                }
            }
        }
    }
}

// MARK: - Optional Support

/// Type-erased protocol so the property wrapper can detect `nil` in generics.
private protocol AnyOptional {
    var isNil: Bool { get }
}

extension Optional: AnyOptional {
    var isNil: Bool { self == nil }
}
