#include "anonstrike/lobby.hpp"

#include <algorithm>
#include <cctype>

namespace anonstrike {
namespace {

bool validRoomCode(std::string_view code) noexcept {
    if (code.size() < 4 || code.size() > 8) return false;
    return std::all_of(code.begin(), code.end(), [](unsigned char ch) {
        return std::isalnum(ch) != 0;
    });
}

bool validMapName(std::string_view name) noexcept {
    if (name.empty() || name.size() > 48) return false;
    return std::all_of(name.begin(), name.end(), [](unsigned char ch) {
        return std::isalnum(ch) != 0 || ch == '_' || ch == '-';
    });
}

LobbyTeam balancedTeam(const LobbyState& lobby) noexcept {
    const auto terrorists = teamCount(lobby, LobbyTeam::Terrorist);
    const auto counterTerrorists = teamCount(lobby, LobbyTeam::CounterTerrorist);
    return terrorists <= counterTerrorists ? LobbyTeam::Terrorist
                                            : LobbyTeam::CounterTerrorist;
}

} // namespace

bool createRoom(LobbyState& lobby, std::string_view roomCode,
                std::string_view mapName, MatchMode mode) {
    if (!validRoomCode(roomCode) || !validMapName(mapName)) return false;
    lobby = LobbyState{};
    lobby.roomCode.assign(roomCode);
    lobby.mapName.assign(mapName);
    lobby.mode = mode;
    lobby.page = LobbyPage::Room;
    lobby.roomOpen = true;
    return true;
}

LobbyPlayer* findPlayer(LobbyState& lobby, std::uint64_t playerId) noexcept {
    for (auto& player : lobby.players)
        if (player.occupied && player.id == playerId) return &player;
    return nullptr;
}

const LobbyPlayer* findPlayer(const LobbyState& lobby, std::uint64_t playerId) noexcept {
    for (const auto& player : lobby.players)
        if (player.occupied && player.id == playerId) return &player;
    return nullptr;
}

std::size_t teamCount(const LobbyState& lobby, LobbyTeam team) noexcept {
    return static_cast<std::size_t>(std::count_if(
        lobby.players.begin(), lobby.players.end(), [team](const LobbyPlayer& player) {
            return player.occupied && player.team == team;
        }));
}

bool joinRoom(LobbyState& lobby, std::uint64_t playerId, std::string_view name) {
    if (!lobby.roomOpen || playerId == 0 || name.empty() || name.size() > 24 ||
        lobby.playerCount >= kLobbyCapacity || findPlayer(lobby, playerId)) return false;

    const auto freeSlot = std::find_if(lobby.players.begin(), lobby.players.end(),
        [](const LobbyPlayer& player) { return !player.occupied; });
    if (freeSlot == lobby.players.end()) return false;

    freeSlot->id = playerId;
    freeSlot->name.assign(name);
    freeSlot->team = balancedTeam(lobby);
    freeSlot->ready = false;
    freeSlot->occupied = true;
    ++lobby.playerCount;
    if (lobby.hostId == 0) lobby.hostId = playerId;
    return true;
}

bool leaveRoom(LobbyState& lobby, std::uint64_t playerId) {
    auto* player = findPlayer(lobby, playerId);
    if (!player) return false;
    *player = LobbyPlayer{};
    --lobby.playerCount;

    if (lobby.hostId == playerId) {
        lobby.hostId = 0;
        for (const auto& candidate : lobby.players) {
            if (candidate.occupied) {
                lobby.hostId = candidate.id;
                break;
            }
        }
    }
    if (lobby.playerCount == 0) {
        lobby.roomOpen = false;
        lobby.roomCode.clear();
        lobby.page = LobbyPage::Home;
    }
    return true;
}

bool assignTeam(LobbyState& lobby, std::uint64_t playerId, LobbyTeam team) {
    auto* player = findPlayer(lobby, playerId);
    if (!player || (team != LobbyTeam::Terrorist &&
                    team != LobbyTeam::CounterTerrorist)) return false;
    if (player->team == team) return true;
    if (teamCount(lobby, team) >= kPlayersPerTeam) return false;
    player->team = team;
    player->ready = false;
    return true;
}

bool setPlayerReady(LobbyState& lobby, std::uint64_t playerId, bool ready) {
    auto* player = findPlayer(lobby, playerId);
    if (!player) return false;
    player->ready = ready;
    return true;
}

bool canStartMatch(const LobbyState& lobby) noexcept {
    if (!lobby.roomOpen || lobby.playerCount != kLobbyCapacity ||
        teamCount(lobby, LobbyTeam::Terrorist) != kPlayersPerTeam ||
        teamCount(lobby, LobbyTeam::CounterTerrorist) != kPlayersPerTeam)
        return false;

    return std::all_of(lobby.players.begin(), lobby.players.end(),
        [](const LobbyPlayer& player) { return player.occupied && player.ready; });
}

bool startMatch(LobbyState& lobby, std::uint64_t requesterId) noexcept {
    if (requesterId != lobby.hostId || !canStartMatch(lobby)) return false;
    lobby.roomOpen = false;
    return true;
}

} // namespace anonstrike
