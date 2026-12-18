c*************************************************************************
c                            IO_READ_HDR_R
c*************************************************************************
c read in header part of the real*8 file
c
c             Input:
c                 iu            ==> unit number to write to
c             Output:
c                 time          ==>  current time (real scalar)
c                 nbod          ==>  number of massive bodies (int scalar)
c                 nleft         ==>  number of active tp (int scalar)
c
c             Returns:
c               io_read_hdr_r     ==>   =0 read ok
c                                    !=0 read failed is set to iostat variable
c Remarks: Record: time (real*8), nbod, nleft (integer*4), 16 bytes.
c          The outputs are unchanged if the read fails.
c Authors:  Hal Levison
c Date:    2/22/94
c Last revision: Thomas A. Stuber; since 05/27/26 tracked on GitHub

      integer function io_read_hdr_r(iu,time,nbod,nleft)

      include '../swift.inc'
      include 'io.inc'

c...  Inputs:
      integer iu

c...  Output
      integer nbod,nleft
      real*8 time

c...  Internals
      real*8 ttmp
      integer*4 nleft4,nbod4
      integer ierr

c----
c...  Executable code


      read(iu,iostat=ierr) ttmp,nbod4,nleft4
      io_read_hdr_r = ierr
      if(ierr.ne.0) then
         return
      endif

      nbod = nbod4
      nleft = nleft4
      time = ttmp

      return
      end     ! io_read_hdr_r.f
c---------------------------------------------------------------------------
