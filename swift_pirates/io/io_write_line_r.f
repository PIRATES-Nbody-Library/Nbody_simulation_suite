c*************************************************************************
c                            IO_WRITE_LINE_R
c*************************************************************************
c write out one line to real*8 binary file.
c
c      Input:
c            iu       ==> unit number to write to
C	     a        ==> semi-major axis or pericentric distance if a parabola
c                          (real scalar)
c            e        ==> eccentricity (real scalar)
C            inc      ==> inclination  (real scalar)
C            capom    ==> longitude of ascending node (real scalar)
C	     omega    ==> argument of perihelion (real scalar)
C	     capm     ==> mean anomoly(real scalar)
c
c Remarks: Record: id (integer*4), a,e,inc,capom,omega,capm (real*8),
c          52 bytes. Before 12/2026: integer*2 id, real*4 elements.
c Authors:  Hal Levison
c Date:    2/22/94
c Last revision: Thomas A. Stuber; since 05/27/26 tracked on GitHub

      subroutine io_write_line_r(iu,id,a,e,inc,capom,omega,capm)

      include '../swift.inc'
      include 'io.inc'

c...  Inputs:
      integer iu,id
      real*8 a,e,inc,capom,omega,capm

c...  Internals
      integer*4 id4


c----
c...  Executable code

      id4 = id

      write(iu) id4,a,e,inc,capom,omega,capm

      return
      end      ! io_write_line_r
c--------------------------------------------------------------------------
