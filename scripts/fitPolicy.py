import math
import random

NUM_SIMULATIONS = 100000

MAX_PACKET_SIZE = 40.0;
MIN_PACKET_SIZE = 201.0;

BIN_SIZE: int  = 2260
M : list[int] = [i for i in range(1, 18)]
POLICIES: list[str] = ["firstFit", "bestFit", "worstFit"]

class Frame:
    m: int
    u: list[int]
    s: int

    def __init__(self, m: int) -> None:
        self.m = m
        self.u = [0] * m
        self.s = math.floor(BIN_SIZE / m)

    def firstFit(self, value) -> bool:
        for i in range(self.m):
            if self.u[i] + value <= self.s:
                self.u[i] += value
                return True

        return False

    def bestFit(self, value) -> bool:
        index: int   = -1
        bestFit: int = self.s

        for i in range(self.m):
            if self.u[i] + value <= self.s:
                fit: int = self.s - self.u[i] - value
                if fit <= bestFit:
                    bestFit = fit;
                    index = i;

        if index != -1:
            self.u[index] += value
            return True

        return False

    def worstFit(self, value) -> bool:
        index: int    = -1
        worstFit: int = -1

        for i in range(self.m):
            if (self.u[i] == 0) & (index != -1):
                continue

            if self.u[i] + value <= self.s:
                fit: int = self.s - self.u[i] - value
                if fit > worstFit:
                    worstFit = fit;
                    index = i;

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
            return False

    def utilization(self) -> float:
        return sum(self.u) / (self.m * self.s)

    def __repr__(self) -> str:
        return "".join([
            f"bin {i}: {self.u[i]} / {self.s}\n" for i in range(self.m)
        ])

def simulate(fitPolicy: str, m: int) -> list[float]:
    res: list[float] = []

    for i in range(NUM_SIMULATIONS):
        f: Frame = Frame(m)

        while(True):
            n: int = math.floor(random.uniform(MIN_PACKET_SIZE, MAX_PACKET_SIZE))
            if f.insert(n, fitPolicy) == False: break

        res.append(f.utilization())

    return res

def main():
    for m in M:
        print("M = ", m)
        res: list[float] = simulate("firstFit", m)
        print("firstFit: ", sum(res)/len(res))
        res: list[float] = simulate("bestFit", m)
        print("bestFit:  ", sum(res)/len(res))
        res: list[float] = simulate("worstFit", m)
        print("worstFit: ", sum(res)/len(res))
        print()

if __name__ == "__main__":
    main()
