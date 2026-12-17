c*************************************************************************
c                            IO_WRITE_HDR_R
c*************************************************************************
c write out header part of the real*8 binary file
c
c             Input:
c                 iu              ==> unit number to write to
c                 time          ==>  current time (real scalar)
c                 nbod          ==>  number of massive bodies (int scalar)
c                 ntp            ==>  number of test particles (int scalar)
c                 istat           ==>  status of the test paricles
c
c Remarks: Record: time (real*8), nbod, nleft (integer*4), 16 bytes.
c          Before 12/2026: real*4 time, integer*2 nbod and nleft.
c Authors:  Hal Levison
c Date:    2/22/94
c Last revision: Thomas A. Stuber; since 05/27/26 tracked on GitHub

      subroutine io_write_hdr_r(iu,time,nbod,ntp,istat)

      include '../swift.inc'
      include 'io.inc'

c...  Inputs:
      integer nbod,ntp,istat(NTPMAX,NSTAT),iu
      real*8 time

c...  Internals
      integer i
      integer*4 nleft4,nbod4

c----
c...  Executable code


c...  calculate number of remaining test particles
      nleft4 = 0
      do i=1,ntp
         if(istat(i,1).eq.0) then
            nleft4 = nleft4 + 1
         endif
      enddo

      nbod4 = nbod

      write(iu) time,nbod4,nleft4

      return
      end     ! io_write_hdr_r.f
c---------------------------------------------------------------------------
