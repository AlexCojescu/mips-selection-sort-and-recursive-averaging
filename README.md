# MIPS Architecture: Selection Sorting & Recursive Frame Averaging

This repository hosts a low-level score-processing engine engineered in MIPS32 assembly and mirrored with a reference implementation in C. The software manages contiguous data arrays natively, executes string formatting procedures, validates user parameters against dynamic thresholds, and leverages deep activation record stack frames (`$sp`) to recursively compute dropped-value averages.

## 📂 Repository Architecture

The project contains the complete algorithmic source models alongside verified environmental output matrices:

### 1. Functional High-Level Paradigm Blueprint (`avgScore.c`)
The logical reference program implementing state validation loops, array pointer tracking, and math kernels:
* **The Summation Core:** Deploys a head-recursive accumulation statement defining the mathematical target base case bounds:
  ```c
  if (len <= 0) return 0;
  return (calcSum(arr, len - 1) + arr[len - 1]);
