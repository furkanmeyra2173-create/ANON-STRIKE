#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <string>
#include <string_view>

namespace anonstrike {

enum class LobbyPage : std::uint8_t { Home, Play, Inventory, Store, Missions, Room, Settings };
enum class MatchMode : std::uint8_t { Practice, TeamDeathmatch, Competitive };
enum class LobbyTeam : std::uint8_t { None, Terrorist, CounterTerrorist };

inline constexpr std::size_t kLobbyCapacity = 10;
inline constexpr std::size_t kPlayersPerTeam = 5;

struct LobbyPlayer {
    std::uint64_t id{0};
    std::string name;
    LobbyTeam team{LobbyTeam::None};
    bool ready{false};
    bool occupied{false};
};

struct LobbyState {
    LobbyPage page{LobbyPage::Home};
    MatchMode mode{MatchMode::Competitive};
    std::string roomCode;
    std::string mapName{"css_india_go"};
    std::array<LobbyPlayer, kLobbyCapacity> players{};
    std::uint64_t hostId{0};
    std::size_t playerCount{0};
    bool roomOpen{false};
};

// The caller supplies a real room code from its room service. This core does
// not generate fake online IDs or pretend that a network service exists.
bool createRoom(LobbyState& lobby, std::string_view roomCode,
                std::string_view mapName, MatchMode mode);
bool joinRoom(LobbyState& lobby, std::uint64_t playerId, std::string_view name);
bool leaveRoom(LobbyState& lobby, std::uint64_t playerId);
bool assignTeam(LobbyState& lobby, std::uint64_t playerId, LobbyTeam team);
bool setPlayerReady(LobbyState& lobby, std::uint64_t playerId, bool ready);
bool canStartMatch(const LobbyState& lobby) noexcept;
bool startMatch(LobbyState& lobby, std::uint64_t requesterId) noexcept;
std::size_t teamCount(const LobbyState& lobby, LobbyTeam team) noexcept;
LobbyPlayer* findPlayer(LobbyState& lobby, std::uint64_t playerId) noexcept;
const LobbyPlayer* findPlayer(const LobbyState& lobby, std::uint64_t playerId) noexcept;

} // namespace anonstrike
