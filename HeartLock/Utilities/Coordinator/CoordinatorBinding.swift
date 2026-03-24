// CoordinatorBinding.swift - HeartLock

import Combine

final class CoordinatorBinding<Value> {

    let subject: PassthroughSubject<Value, Never>

    var publisher: AnyPublisher<Value, Never> {
        subject.eraseToAnyPublisher()
    }

    init() {
        self.subject = PassthroughSubject<Value, Never>()
    }

    func send(_ value: Value) {
        subject.send(value)
    }
}
