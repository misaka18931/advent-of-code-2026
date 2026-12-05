#include <iostream>
#include <array>
#include <ranges>

int day2_part1() {
    const static std::string T = "roygbvroygbv";
    std::string S;
    std::cin >> S;
    
    int res = 0;
    int i = 0, j;
    for (auto c : S) {
        j = i + 1;
        while (T[j] != c) ++j;
        res += j - i;
        i = j % 6;
    }
    std::cout << res << std::endl;
    return 0;
}

constexpr auto id = []() constexpr {
    std::array<uint8_t, 256> res{};
    for (auto [k, c] : std::views::enumerate(" oygbvr"))
        res[c] = k;
    return res;
}();

int day2_part2() {
    std::string S;
    std::cin >> S;
    // nano-optimizations, son
    std::cout << 6 * S.length() - 6 + std::ranges::min(
        S | std::views::transform([](char x) { return id[x]; })
    ) << std::endl;
    return 0;
}
