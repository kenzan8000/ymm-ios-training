/// Holds fetches open until a test releases them.
actor FetchGate {
    private(set) var callCount = 0
    private var release: CheckedContinuation<Void, Never>?
    private var entryWaiter: CheckedContinuation<Void, Never>?

    func enter() async {
        callCount += 1
        entryWaiter?.resume()
        entryWaiter = nil
        await withCheckedContinuation { release = $0 }
    }

    func waitUntilEntered() async {
        if callCount > 0 { return }
        await withCheckedContinuation { entryWaiter = $0 }
    }

    func open() {
        release?.resume()
        release = nil
    }
}
