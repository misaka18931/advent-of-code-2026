# part 1
curl https://adventofcode.com/2026/day/1/input | sort | uniq -c | sort | tail -n 3 | cut -F 3 | string join -n '*' | math
# part 2
curl https://adventofcode.com/2026/day/1/input | sort | uniq -c | sort | head -n 3 | cut -F 3 | string join -n '*' | math
