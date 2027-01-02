import random
import statistics

SEED = 42
NUM_SIMULATIONS = 100_000

MIN_PACKET_SIZE = 40
MAX_PACKET_SIZE = 200

BIN_SIZE = 2260
M_VALUES = range(1, 19)
POLICIES = ("firstFit", "bestFit", "worstFit")


class Frame:
    m: int
    u: list[int]
    s: int

    def __init__(self, m: int) -> None:
        self.m = m
        self.u = [0] * m
        self.s = BIN_SIZE // m

    def firstFit(self, value: int) -> bool:
        for i in range(self.m):
            if self.u[i] + value <= self.s:
                self.u[i] += value
                return True
        return False

    def bestFit(self, value: int) -> bool:
        index: int = -1
        bestFit: int = self.s

        for i in range(self.m):
            if self.u[i] + value <= self.s:
                fit: int = self.s - self.u[i] - value
                if fit < bestFit:
                    bestFit = fit
                    index = i

        if index != -1:
            self.u[index] += value
            return True
        return False

    def worstFit(self, value: int) -> bool:
        index: int = -1
        worstFit: int = -1

        for i in range(self.m):
            if self.u[i] + value <= self.s:
                fit: int = self.s - self.u[i] - value
                if fit > worstFit:
                    worstFit = fit
                    index = i

        if index != -1:
            self.u[index] += value
            return True
        return False

    def insert(self, n: int, fitPolicy: str) -> bool:
        if fitPolicy == "firstFit":
            return self.firstFit(n)
        elif fitPolicy == "bestFit":
            return self.bestFit(n)
        elif fitPolicy == "worstFit":
            return self.worstFit(n)
        else:
            raise ValueError(f"unknown fit policy: {fitPolicy!r}")

    def utilization(self) -> float:
        return sum(self.u) / (self.m * self.s)


def simulate(fitPolicy: str, m: int) -> list[float]:
    rng = random.Random(SEED + m)
    res: list[float] = []

    for _ in range(NUM_SIMULATIONS):
        f = Frame(m)

        while f.insert(rng.randint(MIN_PACKET_SIZE, MAX_PACKET_SIZE), fitPolicy):
            pass

        res.append(f.utilization())

    return res


def meanStddev(samples: list[float]) -> tuple[float, float]:
    return statistics.fmean(samples), statistics.stdev(samples)


def main() -> None:
    print("M |      firstFit |       bestFit |      worstFit")
    print("  |   mean    std |   mean    std |   mean    std")

    for m in M_VALUES:
        parts = [str(m)]
        for policy in POLICIES:
            mean, sd = meanStddev(simulate(policy, m))
            parts.append(f"{mean:6.4f} {sd:6.4f}")
        print(" | ".join(parts))

if __name__ == "__main__":
    main()
