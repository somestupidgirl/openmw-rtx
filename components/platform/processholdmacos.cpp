// macOS (AMDRadeonRDNA4's port): the crash monitor, the one holder, never starts there (crashpadclientmacos.cpp), so
// nothing is held, and a hold of nothing answers as the header says: ended, and nothing to end it by.

#include "processhold.hpp"

namespace Platform
{
    ProcessHold::ProcessHold(std::uint32_t id)
        : mId(id)
    {
    }

    void ProcessHold::Closing::close(const Handle) noexcept {}

    ProcessEnd ProcessHold::end() const
    {
        return ProcessEnd::Failed;
    }

    bool ProcessHold::waitForEnd(std::chrono::milliseconds) const
    {
        return true;
    }
}
