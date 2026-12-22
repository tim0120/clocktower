#!/bin/zsh
set -euo pipefail
cd "${0:A:h:h}"
mkdir -p .build
xcrun swiftc -swift-version 6 -parse-as-library \
    Sources/StatusItemClick.swift Tests/StatusItemClickTests.swift -o .build/StatusItemClickTests
.build/StatusItemClickTests
