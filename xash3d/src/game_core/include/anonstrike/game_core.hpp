#pragma once

#include <cstdint>
#include <string_view>

namespace anonstrike {

enum class Team : std::uint8_t { None, Terrorist, CounterTerrorist };
enum class RoundPhase : std::uint8_t { Waiting, Live, TerroristsWon, CounterTerroristsWon, Draw };

struct WeaponDefinition {
    std::string_view id;
    int damage;
    int magazineSize;
    int reserveAmmo;
    float fireIntervalSeconds;
    float reloadSeconds;
};

struct PlayerState {
    Team team{Team::None};
    int health{100};
    int magazine{30};
    int reserveAmmo{90};
    bool alive{true};
};

struct RoundState {
    RoundPhase phase{RoundPhase::Waiting};
    int roundNumber{0};
    int terroristsAlive{0};
    int counterTerroristsAlive{0};
};

const WeaponDefinition& ak47() noexcept;
void resetPlayer(PlayerState& player, Team team, const WeaponDefinition& weapon) noexcept;
bool applyDamage(PlayerState& target, int damage) noexcept;
bool canFire(const PlayerState& player) noexcept;
bool consumeShot(PlayerState& player) noexcept;
bool reload(PlayerState& player, const WeaponDefinition& weapon) noexcept;
void beginRound(RoundState& round, int terrorists, int counterTerrorists) noexcept;
RoundPhase evaluateRound(RoundState& round) noexcept;

} // namespace anonstrike
