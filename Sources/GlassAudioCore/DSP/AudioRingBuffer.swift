import Foundation

public struct AudioRingBuffer: Sendable {
    private var storage: [Float]
    private var readIndex: Int = 0
    private var writeIndex: Int = 0
    private var availableSamples: Int = 0

    public let capacity: Int

    public init(capacity: Int) {
        precondition(capacity > 0, "capacity must be positive")
        self.capacity = capacity
        self.storage = Array(repeating: 0, count: capacity)
    }

    public var readableSamples: Int {
        availableSamples
    }

    public var writableSamples: Int {
        capacity - availableSamples
    }

    @discardableResult
    public mutating func write(_ samples: some Collection<Float>) -> Int {
        let count = min(samples.count, writableSamples)
        var written = 0

        for sample in samples.prefix(count) {
            storage[writeIndex] = sample
            writeIndex = (writeIndex + 1) % capacity
            written += 1
        }

        availableSamples += written
        return written
    }

    public mutating func read(count requestedCount: Int) -> [Float] {
        let count = min(max(0, requestedCount), readableSamples)
        var output: [Float] = []
        output.reserveCapacity(count)

        for _ in 0..<count {
            output.append(storage[readIndex])
            readIndex = (readIndex + 1) % capacity
        }

        availableSamples -= count
        return output
    }
}
