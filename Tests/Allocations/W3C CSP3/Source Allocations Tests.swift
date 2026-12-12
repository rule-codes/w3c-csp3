#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import Testing
    import W3C_CSP3

    extension Allocations {
        static let source: W3C.CSP3.Source = .self
        static let sources: [W3C.CSP3.Source] = [.self]
        static let directive: W3C.CSP3.Directive = .upgradeInsecureRequests
        static let directives: [W3C.CSP3.Directive] = [.upgradeInsecureRequests]
        static let content = "a"
        static let bytes: [Byte] = [Byte(bitPattern: 1)]
        static let host = "example.com"

        @Test
        func `a directive keeps the serialized sources in one array`() {
            Self.record("W3C.CSP3.Directive.init(_:sources:)", expected: 1) {
                Benchmark.consume(W3C.CSP3.Directive(.defaultSrc, sources: Self.sources))
            }
        }

        @Test
        func `W3C.CSP3.Directive.baseURI(_:) keeps one array`() {
            Self.record("W3C.CSP3.Directive.baseURI(_:)", expected: 1) {
                Benchmark.consume(W3C.CSP3.Directive.baseURI(Self.source))
            }
        }

        @Test
        func `W3C.CSP3.Directive.childSrc(_:) keeps one array`() {
            Self.record("W3C.CSP3.Directive.childSrc(_:)", expected: 1) {
                Benchmark.consume(W3C.CSP3.Directive.childSrc(Self.source))
            }
        }

        @Test
        func `W3C.CSP3.Directive.connectSrc(_:) keeps one array`() {
            Self.record("W3C.CSP3.Directive.connectSrc(_:)", expected: 1) {
                Benchmark.consume(W3C.CSP3.Directive.connectSrc(Self.source))
            }
        }

        @Test
        func `W3C.CSP3.Directive.defaultSrc(_:) keeps one array`() {
            Self.record("W3C.CSP3.Directive.defaultSrc(_:)", expected: 1) {
                Benchmark.consume(W3C.CSP3.Directive.defaultSrc(Self.source))
            }
        }

        @Test
        func `W3C.CSP3.Directive.fontSrc(_:) keeps one array`() {
            Self.record("W3C.CSP3.Directive.fontSrc(_:)", expected: 1) {
                Benchmark.consume(W3C.CSP3.Directive.fontSrc(Self.source))
            }
        }

        @Test
        func `W3C.CSP3.Directive.formAction(_:) keeps one array`() {
            Self.record("W3C.CSP3.Directive.formAction(_:)", expected: 1) {
                Benchmark.consume(W3C.CSP3.Directive.formAction(Self.source))
            }
        }

        @Test
        func `W3C.CSP3.Directive.frameAncestors(_:) keeps one array`() {
            Self.record("W3C.CSP3.Directive.frameAncestors(_:)", expected: 1) {
                Benchmark.consume(W3C.CSP3.Directive.frameAncestors(Self.source))
            }
        }

        @Test
        func `W3C.CSP3.Directive.frameSrc(_:) keeps one array`() {
            Self.record("W3C.CSP3.Directive.frameSrc(_:)", expected: 1) {
                Benchmark.consume(W3C.CSP3.Directive.frameSrc(Self.source))
            }
        }

        @Test
        func `W3C.CSP3.Directive.imgSrc(_:) keeps one array`() {
            Self.record("W3C.CSP3.Directive.imgSrc(_:)", expected: 1) {
                Benchmark.consume(W3C.CSP3.Directive.imgSrc(Self.source))
            }
        }

        @Test
        func `W3C.CSP3.Directive.manifestSrc(_:) keeps one array`() {
            Self.record("W3C.CSP3.Directive.manifestSrc(_:)", expected: 1) {
                Benchmark.consume(W3C.CSP3.Directive.manifestSrc(Self.source))
            }
        }

        @Test
        func `W3C.CSP3.Directive.mediaSrc(_:) keeps one array`() {
            Self.record("W3C.CSP3.Directive.mediaSrc(_:)", expected: 1) {
                Benchmark.consume(W3C.CSP3.Directive.mediaSrc(Self.source))
            }
        }

        @Test
        func `W3C.CSP3.Directive.objectSrc(_:) keeps one array`() {
            Self.record("W3C.CSP3.Directive.objectSrc(_:)", expected: 1) {
                Benchmark.consume(W3C.CSP3.Directive.objectSrc(Self.source))
            }
        }

        @Test
        func `W3C.CSP3.Directive.scriptSrc(_:) keeps one array`() {
            Self.record("W3C.CSP3.Directive.scriptSrc(_:)", expected: 1) {
                Benchmark.consume(W3C.CSP3.Directive.scriptSrc(Self.source))
            }
        }

        @Test
        func `W3C.CSP3.Directive.scriptSrcAttr(_:) keeps one array`() {
            Self.record("W3C.CSP3.Directive.scriptSrcAttr(_:)", expected: 1) {
                Benchmark.consume(W3C.CSP3.Directive.scriptSrcAttr(Self.source))
            }
        }

        @Test
        func `W3C.CSP3.Directive.scriptSrcElem(_:) keeps one array`() {
            Self.record("W3C.CSP3.Directive.scriptSrcElem(_:)", expected: 1) {
                Benchmark.consume(W3C.CSP3.Directive.scriptSrcElem(Self.source))
            }
        }

        @Test
        func `W3C.CSP3.Directive.styleSrc(_:) keeps one array`() {
            Self.record("W3C.CSP3.Directive.styleSrc(_:)", expected: 1) {
                Benchmark.consume(W3C.CSP3.Directive.styleSrc(Self.source))
            }
        }

        @Test
        func `W3C.CSP3.Directive.styleSrcAttr(_:) keeps one array`() {
            Self.record("W3C.CSP3.Directive.styleSrcAttr(_:)", expected: 1) {
                Benchmark.consume(W3C.CSP3.Directive.styleSrcAttr(Self.source))
            }
        }

        @Test
        func `W3C.CSP3.Directive.styleSrcElem(_:) keeps one array`() {
            Self.record("W3C.CSP3.Directive.styleSrcElem(_:)", expected: 1) {
                Benchmark.consume(W3C.CSP3.Directive.styleSrcElem(Self.source))
            }
        }

        @Test
        func `W3C.CSP3.Directive.workerSrc(_:) keeps one array`() {
            Self.record("W3C.CSP3.Directive.workerSrc(_:)", expected: 1) {
                Benchmark.consume(W3C.CSP3.Directive.workerSrc(Self.source))
            }
        }

        @Test
        func `a policy keeps an array of distinct directives as given`() {
            Self.record("W3C.CSP3.Policy.init(_:)", expected: 0) {
                Benchmark.consume(W3C.CSP3.Policy(Self.directives))
            }
        }

        @Test
        func `a variadic policy keeps the array of its arguments`() {
            Self.record("W3C.CSP3.Policy.init(_:)", expected: 1) {
                Benchmark.consume(W3C.CSP3.Policy(Self.directive))
            }
        }

        @Test
        func `a hash of a string encodes its bytes, digest and base64 text`() {
            Self.record("W3C.CSP3.Source.Hash.init(_:of:)", expected: 5) {
                Benchmark.consume(W3C.CSP3.Source.Hash(.sha256, of: Self.content))
            }
        }

        @Test
        func `a hash of bytes encodes its digest and base64 text`() {
            Self.record("W3C.CSP3.Source.Hash.init(_:of:)", expected: 4) {
                Benchmark.consume(W3C.CSP3.Source.Hash(.sha256, of: Self.bytes))
            }
        }

        @Test
        func `a hash source of a string`() {
            Self.record("W3C.CSP3.Source.hash(_:of:)", expected: 5) {
                Benchmark.consume(W3C.CSP3.Source.hash(.sha256, of: Self.content))
            }
        }

        @Test
        func `a hash source of bytes`() {
            Self.record("W3C.CSP3.Source.hash(_:of:)", expected: 4) {
                Benchmark.consume(W3C.CSP3.Source.hash(.sha256, of: Self.bytes))
            }
        }

        @Test
        func `a host source parses its host as an RFC 3986 host`() {
            Self.record("W3C.CSP3.Source.host(_:)", expected: 4) {
                do throws(W3C.CSP3.Source.Error) {
                    Benchmark.consume(try W3C.CSP3.Source.host(Self.host))
                } catch {}
            }
        }
    }
#endif
