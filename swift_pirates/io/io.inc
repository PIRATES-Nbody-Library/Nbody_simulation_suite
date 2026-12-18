c*************************************************************************
c                        IO.INC
c*************************************************************************
C Include file for io routines
c
c Author:  Hal Levison
c Date:    2/21/94
c Last revision: T. A. Stuber, since 05/27/26 tracked on GitHub

c...   number of bits in iflgchk
       integer IO_NBITS
       parameter(IO_NBITS=6)
c                          bit 0 set ==>  write XDR binary file
c                                         (real*4 elements, needs FXDR)
c                          bit 1 set ==>  write real*8 binary file
c                                         swift_rmvs3_multirun also
c                                         writes xv8_<outfile> (real*8
c                                         positions and velocities)
c                                         Bits 0 and 1 are exclusive
c                          bit 2 set ==>  calc energy of system wrt time
c                          bit 3 set ==>  calc jacobi of the test particles
c                          bit 4 set ==>  check if particles are removed
c                          bit 5 set ==>  include J2 and J4 terms
c                          The parameter file lists the bits from
c                          bit 5 down to bit 0. README.first calls
c                          them L1 to L6: L1 is bit 5, L6 is bit 0.
c-------------------------------------------------------------------------
