def diff_conv(L1: list[Integer], L2: list[Integer]):
    n = len(L1)
    return convolution(list(reversed(L1)), L2)[n-1:]


def min_period(s: str):
    if s == '':
        return 0
    CHARSET = "roygbv"
    f = [1 if c in CHARSET else 0 for c in s]
    occr = diff_conv(f, f)
    for x in CHARSET:
        g = [1 if c == x else 0 for c in s]
        occr = [x - y for x, y in zip(occr, diff_conv(g, g))]
    occr.append(0)
    for i in range(1, len(occr)):
        for j in range(2 * i, len(occr), i):
            occr[i] += occr[j]
    return occr[1:].index(0) + 1

print(sum(map(min_period, open("4.in").read().splitlines())))

print(min_period(''.join((open("4.in").read().splitlines()))))
