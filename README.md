The goal of this experiment is to study how signal power decreases with distance in a two
ray propagation environment, and to investigate how using directional receiver antennas
can reduce the impact of ground reflection interference. The received power is plotted on a
log-log scale for four different receiver antenna gains and compared to a simplified piecewise
linear path loss model.

The Two-Ray Ground Reflection Model
In real-world wireless communication, a transmitted signal does not travel in a single straight
line to the receiver. Instead, it arrives via multiple paths. The two-ray model accounts for
two signal copies reaching the receiver:
1. The Line-of-Sight (LOS) ray: the direct path from transmitter to receiver.
2. The Ground-reflected ray: the signal that bounces off the ground before reaching
the receiver.

These two rays can add (constructive interference, boosting signal) or cancel (destructive
interference, dropping signal), producing the oscillating behavior visible in the plots.
The received power is computed by summing the contributions of both rays. Each ray is
modeled as a complex phasor that captures both its amplitude decay with distance and its
phase shift due to travel. The LOS ray uses transmitter gain Gl, and the ground-reflected
ray uses receiver gain Gr.
