let A = curl https://adventofcode.com/2026/day/3/input | split row "\n" | split chars

def part_1 [A: list<list<string>>] {
    let n = $A | length
    1..($n - 1) | each {
        |len| 0..($n - $len - 1) | each {
            |x| 0..($n - $len - 1) | each {
                |y| if (
                        (($A | get $x | get $y) == '#')
                        and (($A | get ($x + $len) | get $y) == '#')
                        and (($A | get $x | get ($y + $len)) == '#')
                        and (($A | get ($x + $len) | get ($y + $len)) == '#')
                    ) {
                        1
                    } else {
                        0
                    }
            } | math sum
        } | math sum
    } | math sum
}

use std-rfc/iter prod

def part_2 [A: list<list<string>>] {
    let n = $A | length
    let T = 0..($n - 1)
    let coords = prod { x: ($T | each {}), y: ($T | each {}) }
    $coords | par-each { |a|
        $coords | each { |b| if $a != $b {
            let dx = $b.x - $a.x
            let dy = $b.y - $a.y
            let rect = [
                $a,
                $b,
                {x: ($a.x + $dy), y: ($a.y - $dx)},
                {x: ($a.x + $dx + $dy), y: ($a.y - $dx + $dy)}
            ]
            if ($rect | all { |e| (
                    ($e.x in $T)
                    and ($e.y in $T)
                    and ((($A | get $e.x | get $e.y) == '#'
            )))}) { 1 } else { 0 }
        }} | append 0 | math sum
    } | math sum | $in // 4
}
