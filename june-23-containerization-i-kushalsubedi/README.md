[![Review Assignment Due Date](https://classroom.github.com/assets/deadline-readme-button-22041afd0340ce965d47ae6ef1cefeee28c7c493a6346c4f15d667ab976d596c.svg)](https://classroom.github.com/a/93B0sVst)
# Containerization I Assignments

**Q1.**
1. Make an account in https://hub.docker.com.
2. Build a docker image which just prints **hello class** and exits.

**Q2.**
1. Pull this image `docker pull docker.io/redis:6.0-bookworm`.
2. Find out the commands that were used to create this image using the command `docker inspect`.
3. Export this image into `tar` format.

**Q3.**
1. Run the image that you downloaded previously.
2. Check the CPU and memory usage of the container using `docker stats`.
3. Limit the CPU and memory usage to the amount that you see ideal for this container. (Hint: which Docker command should have this option?)

**Q4.**
1. Create a new Docker volume and name it `volume-${your_name}`.
2. Create a container using `https://hub.docker.com/_/busybox` that uses this new volume and perform the following:
    - Container name should be `container-${your_name}`.
    - Network mode should be `none`.
    - Volume should be mounted at `/data`.
    - Container should write something inside `/data/assignment.txt`.
3. Create another container using `https://hub.docker.com/_/busybox` that uses the volume created in step 1 and read the content of `/data/assignment.txt`.
4. Delete the volume and the containers created in this assignment.

## Deadline
24th June 2025, 9:00 AM NPT

## NOTES:

- Assignment should be submitted by the deadline set up by the trainers.
- Trainers will grade your assignment via Github Classroom.
