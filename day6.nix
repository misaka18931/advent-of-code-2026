lib: inputFile: with lib; let
    inherit (builtins) hasAttr length getAttr getFile;
    abs = x: if x < 0 then 0 - x else x;
    input = readFile inputFile;
    graph = zipAttrs (concatMap (
        line: let
            parts = splitString "-" line;
            u = head parts;
            v = splitString "," (last parts);
        in (map (x: {"${u}" = x;}) v) ++ (map (x: {"${x}" = u;}) v)
    ) (splitString "\n" input));

    # bfs :: (Attrs -> String -> Attrs) -> Attrs -> Attrs
    bfs = update: init: let
        fixed = converge (prev: let
            new = mergeAttrsList (map (update prev.state) prev.front);
        in {
            state = new // prev.state;
            front = filter (elm: !hasAttr elm prev.state) (attrNames new);
        }) { state = init; front = attrNames init; };
    in fixed.state;

    layer = bfs (layer: u:
        genAttrs (getAttr u graph) (_: (getAttr u layer) + 1)
    ) (genAttrs (attrNames (filterAttrs (_: vs: (length vs) < 4) graph)) (_: 0));

    centerLayer = foldl max 0 (attrValues layer);
    center = head (attrNames (filterAttrs (_: n: n == centerLayer) layer));

    distance = s: t: getAttr t (bfs (dist: u:
        genAttrs (getAttr u graph) (v: (getAttr u dist) + 1)
    ) { "${toString s}" = 0; });

    equ = s: x: y: n: let
        z = distance s (toString n);
    in {
        sum  = [ (x + y + z)      (x + y - z) ];
        diff = [ (x - y + z)      (x - y - z) ];
        check = x': y': (abs (x' - x)) + (abs (y' - y)) == z;
    };

    solve = { check, diff, sum }:
        head (unique (filter ({x, y}:
            all (p: p x y) check 
        ) (mapCartesianProduct ({sum, diff}: {
            x = (sum + diff) / 2;
            y = (sum - diff) / 2;
        }) { inherit diff sum; })));

    auxId = 20;
    aux = let
        equ' = equ auxId;
    in solve (zipAttrsWith (_: flatten) [
        (equ' 47 30 1)
        (equ' 29 59 2)
        (equ' 56 35 3)
    ]);

    equs = let
        equ' = equ 2026;
    in zipAttrsWith (_: flatten) [
        (equ' 47    30    1)
        (equ' 29    59    2)
        (equ' 56    35    3)
        (equ' aux.x aux.y auxId)
    ];
in {
    part1 = center;
    part2 = with solve equs; "${toString x},${toString y}";
}