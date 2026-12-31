# PID speed control of a Maxon RE 35 DC motor

A MATLAB and Simulink project that models a real 48 V motor from its datasheet and designs a PID controller for its speed.

![Speed with and without the controller](docs/open-vs-closed-loop.png)

Course project for EE 331, Principles of Automatic Control, King Abdulaziz University, 2026.

## Results

| | No controller | With PID |
|---|---|---|
| Rise time | 10.7 ms | 4.3 ms |
| Settling time | 19.4 ms | 6.6 ms |
| Overshoot | 0% | 1.9% |
| Speed lost under a 0.05 N·m load | 39.7 rad/s, and it stays lost | 10.4 rad/s, then it recovers fully |

- **Stability:** the phase margin is 79.7° at 404 rad/s, and the gain margin is infinite.
- **Different inertia:** with the rotor inertia changed by ±20%, the overshoot stays under 4.5% and the motor stays stable.
- **Hotter motor:** changing the winding resistance by ±20% moves the open-loop speed by only 0.1%.

![Speed drop when a load is added](docs/load-disturbance.png)

![Bode plot with the stability margins](docs/bode.png)

## The model

The motor has two equations, one mechanical and one electrical:

```math
J\frac{d\omega}{dt} + b\omega = Ki - T_{load}
\qquad\qquad
L\frac{di}{dt} + Ri + K\omega = V
```

Together they give the transfer function from voltage to speed:

```math
P(s) = \frac{K}{(Js+b)(Ls+R)+K^2}
```

| Value | | Source |
|---|---|---|
| Resistance R | 3.09 Ω | Datasheet, order number 273755 |
| Inductance L | 0.87 mH | Datasheet |
| Torque constant K | 62.2 mN·m/A | Datasheet |
| Rotor inertia J | 65.0 g·cm² | Datasheet |
| Friction b | 6.29 × 10⁻⁶ N·m·s/rad | Worked out from the no-load current and speed |

The controller is C(s) = Kp + Ki/s + Kd·s, with Kp = 0.12, Ki = 30 and Kd = 0.00001.

## Simulink

The same loop was also built in Simulink, and it gave the same response.

![Simulink model](docs/simulink-model.png)

Block settings: a step to 761.31 rad/s, the PID gains above, a transfer function of `[0.0622]` over `[5.655e-9 2.009e-5 3.888e-3]`, and a stop time of 0.03 s.

## Run it

You need MATLAB with the Control System Toolbox. Each script runs on its own.

| Script | What it does |
|---|---|
| `s1_open_loop.m` | Builds the model and shows the motor without a controller |
| `s2_root_locus.m` | Draws the root locus |
| `s3_pid_design.m` | Adds the PID controller and compares it with the open loop |
| `s4_sensitivity_and_disturbance.m` | Changes the inertia and resistance, then adds a load |
| `s5_bode_margins.m` | Draws the Bode plot and finds the stability margins |

## Limits

The model has no voltage or current limit. For a full-speed step the controller asks for around 90 V and the current peaks near 25 A, which a real 48 V supply could not give. A real motor would respond more slowly, and the controller would also need a voltage limit and anti-windup.
