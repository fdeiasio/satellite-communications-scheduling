import argparse
import math
import random
import statistics

SEED = 42
NUM_SIMULATIONS = 100_000
CONFIDENCE_LEVEL = 0.99
T_CRITICAL = 2.575878470400052

MIN_PACKET_SIZE = 40
MAX_PACKET_SIZE = 200

BIN_SIZE = 2260
M_VALUES = range(1, 19)
POLICIES = {
    "first",
    "worst",
    "best",
}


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
            if self.u[i] > 0 and self.u[i] + value <= self.s:
                fit: int = self.s - self.u[i] - value
                if fit > worstFit:
                    worstFit = fit
                    index = i

        if index != -1:
            self.u[index] += value
            return True
        return self.firstFit(value)

    def insert(self, n: int, fitPolicy: str) -> bool:
        if fitPolicy == "first":
            return self.firstFit(n)
        elif fitPolicy == "best":
            return self.bestFit(n)
        elif fitPolicy == "worst":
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


def mean(samples: list[float]) -> float:
    return statistics.fmean(samples)


def stddev(samples: list[float]) -> float:
    return statistics.stdev(samples)


def margin(sd: float, n: int) -> float:
    return T_CRITICAL * sd / math.sqrt(n)


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("-p", "--policy", choices=POLICIES, required=True)
    args = parser.parse_args()

    print(f"   |   mean | stddev | {CONFIDENCE_LEVEL:.0%} CI")

    for m in M_VALUES:
        samples = simulate(args.policy, m)
        meanValue = mean(samples)
        sd = stddev(samples)
        ciMargin = margin(sd, len(samples))
        print(f"{m:>2} | {meanValue:6.4f} | {sd:6.4f} | +- {ciMargin:6.4f}")


if __name__ == "__main__":
    main()
