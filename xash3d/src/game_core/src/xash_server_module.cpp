// ANON STRIKE clean-room Xash3D server-module bridge.
// No Valve/GoldSrc SDK headers or implementation code are included.
#include <cstddef>
#include <cstdint>
#include <cstring>

namespace {
using GenericCallback = void (*)();
constexpr std::size_t kDllFunctionCount = 50;
constexpr int kInterfaceVersion = 140;

// Stable callback slots in the v140 server-module ABI.
enum CallbackSlot : std::size_t {
    Spawn = 1,
    Restore = 8,
    ClientConnect = 15,
    GetGameDescription = 28,
    SysError = 33,
    PlayerMoveInit = 35,
    PlayerMoveTextureType = 36,
    RegisterEncoders = 41,
    AddToFullPack = 39,
    GetWeaponData = 42,
    ConnectionlessPacket = 45,
    GetHullBounds = 46,
    InconsistentFile = 48,
    AllowLagCompensation = 49
};

void noOperation() noexcept {}
void gameInit() noexcept {}
int spawnEntity(void*) noexcept { return 1; }
int restoreEntity(void*, void*, int) noexcept { return 0; }
int clientConnect(void*, const char*, const char*, char*) noexcept { return 1; }
const char* gameDescription() noexcept { return "ANON STRIKE"; }
void engineError(const char*) noexcept {}
void playerMoveInit(void*) noexcept {}
char playerMoveTextureType(char*) noexcept { return 'C'; }
void registerEncoders() noexcept {}
int addToFullPack(void*, int, void*, void*, int, int, unsigned char*) noexcept { return 0; }
int getWeaponData(void*, void*) noexcept { return 0; }
int connectionlessPacket(const void*, const char*, char*, int*) noexcept { return 0; }
int getHullBounds(int, float*, float*) noexcept { return 0; }
int inconsistentFile(const void*, const char*, char*) noexcept { return 0; }
int allowLagCompensation() noexcept { return 0; }

template <typename Function>
GenericCallback callback(Function function) noexcept {
    return reinterpret_cast<GenericCallback>(function);
}

static_assert(sizeof(GenericCallback) == sizeof(void*),
              "This bridge requires pointer-sized function pointers");
static_assert(kDllFunctionCount * sizeof(GenericCallback) == 400,
              "Unexpected ARM64 callback table layout");
} // namespace

extern "C" {

__attribute__((visibility("default")))
void GiveFnptrsToDll(void* engineFunctions, void* globalVariables) noexcept {
    (void)engineFunctions;
    (void)globalVariables;
}

__attribute__((visibility("default")))
int GetEntityAPI2(void* outputTable, int* interfaceVersion) noexcept {
    if (outputTable == nullptr || interfaceVersion == nullptr)
        return 0;

    if (*interfaceVersion != kInterfaceVersion) {
        *interfaceVersion = kInterfaceVersion;
        return 0;
    }

    GenericCallback callbacks[kDllFunctionCount];
    for (auto& entry : callbacks)
        entry = callback(&noOperation);

    callbacks[0] = callback(&gameInit);
    callbacks[Spawn] = callback(&spawnEntity);
    callbacks[Restore] = callback(&restoreEntity);
    callbacks[ClientConnect] = callback(&clientConnect);
    callbacks[GetGameDescription] = callback(&gameDescription);
    callbacks[SysError] = callback(&engineError);
    callbacks[PlayerMoveInit] = callback(&playerMoveInit);
    callbacks[PlayerMoveTextureType] = callback(&playerMoveTextureType);
    callbacks[RegisterEncoders] = callback(&registerEncoders);
    callbacks[AddToFullPack] = callback(&addToFullPack);
    callbacks[GetWeaponData] = callback(&getWeaponData);
    callbacks[ConnectionlessPacket] = callback(&connectionlessPacket);
    callbacks[GetHullBounds] = callback(&getHullBounds);
    callbacks[InconsistentFile] = callback(&inconsistentFile);
    callbacks[AllowLagCompensation] = callback(&allowLagCompensation);

    std::memcpy(outputTable, callbacks, sizeof(callbacks));
    return 1;
}

} // extern "C"
