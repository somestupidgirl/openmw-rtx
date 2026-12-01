// macOS (AMDRadeonRDNA4's port): no monitor (crashpadclientmacos.cpp refuses to start one). What the shared code names
// is here, answering that there is nothing to read.

#include <cstdint>
#include <functional>
#include <optional>
#include <string>
#include <vector>

#include "crashpadmonitorsystem.hpp"

namespace Crash::Monitor
{
    bool isHeld(const Platform::ProcessHold&)
    {
        return false;
    }

    std::optional<std::uint32_t> exitCode(const Platform::ProcessHold&)
    {
        return std::nullopt;
    }

    bool readWhole(const Platform::ProcessHold&, const SnapshotStamp&,
        const std::function<bool(const crashpad::ProcessSnapshot&)>&)
    {
        return false;
    }

    std::int32_t runHandler(std::vector<std::string>&, const HandlerParts&)
    {
        return 1;
    }

    std::string describeException(const crashpad::ExceptionSnapshot&, std::uint32_t)
    {
        return {};
    }

    std::string describeExitCode(std::uint32_t code)
    {
        return std::to_string(code);
    }

    bool isCrashCode(std::uint32_t)
    {
        return false;
    }
}
