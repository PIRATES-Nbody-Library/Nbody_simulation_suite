c***********************************************************************
c                         IO_WRITE_FRAME_XV8
c***********************************************************************
c write out a whole frame of heliocentric positions and velocities
c to a real*8 stream file. both massive and test particles
c
c             Input:
c                 time          ==>  current time (real scalar)
c                 nstep         ==>  step number, 0 at t0 (integer*8)
c                 nbod          ==>  number of massive bodies (int scalar)
c                 ntp           ==>  number of test particles (int scalar)
c                 mass          ==>  mass of bodies (real array)
c                 xh,yh,zh      ==>  current position in helio coord
c                                    (real arrays)
c                 vxh,vyh,vzh   ==>  current velocity in helio coord
c                                    (real arrays)
c                 xht,yht,zht   ==>  current part position in helio coord
c                                    (real arrays)
c                 vxht,vyht,vzht ==> current velocity in helio coord
c                                    (real arrays)
c                 istat         ==>  status of the test particles
c                                    (2d integer array)
c                                    istat(i,1) = 0 ==> active: = 1 not
c                 oname         ==>  output file name (character string)
c                 iu            ==>  unit number to write to
c                 fopenstat     ==>  The status flag for the open
c                                    statement of the first call
c                                    (character*256)
c
c Remarks: Fortran stream file (access='stream'), native byte order,
c          no record markers. One frame:
c            time (real*8), nstep (integer*8),
c            nbod, nleft (integer*4)                      24 bytes
c            mass(1:nbod) (real*8)
c            for i = 2..nbod: xh yh zh vxh vyh vzh (real*8)
c            index i of each active tp, increasing (integer*4)
c            for the same tp: xht yht zht vxht vyht vzht (real*8)
c          Frame size: 24 + 8*nbod + 48*(nbod-1) + 52*nleft bytes.
c          First call: new -> status new, unknown -> status replace,
c          append -> status unknown with position append. Later
c          calls: status old, position append.
c          Based on io_write_frame_r
c Authors:  Thomas A. Stuber
c Date:    12/2026
c Last revision:

      subroutine io_write_frame_xv8(time,nstep,nbod,ntp,mass,xh,yh,zh,
     &           vxh,vyh,vzh,xht,yht,zht,vxht,vyht,vzht,istat,oname,
     &           iu,fopenstat)

      include '../swift.inc'
      include 'io.inc'

c...  Inputs:
      integer nbod,ntp,iu
      integer*8 nstep
      real*8 mass(nbod),time
      integer istat(NTPMAX,NSTAT)
      real*8 xh(nbod),yh(nbod),zh(nbod)
      real*8 vxh(nbod),vyh(nbod),vzh(nbod)
      real*8 xht(ntp),yht(ntp),zht(ntp)
      real*8 vxht(ntp),vyht(ntp),vzht(ntp)
      character*256 oname,fopenstat

c...  Internals
      integer i,j,ierr
      integer*4 nbod4,nleft4
      integer*4 idx(NTPMAX)
      character*7 ostat
      character*6 opos
      integer i1st    ! =0 first time through; =1 after
      data i1st/0/
      save i1st

c----
c...  Executable code

c...  status and position of the open statement
      if(i1st.eq.0) then
         if((fopenstat(1:3).eq.'new').or.
     &        (fopenstat(1:3).eq.'NEW')) then
            ostat = 'new'
            opos = 'asis'
         else if((fopenstat(1:7).eq.'unknown').or.
     &           (fopenstat(1:7).eq.'UNKNOWN')) then
            ostat = 'replace'
            opos = 'asis'
         else if((fopenstat(1:6).eq.'append').or.
     &           (fopenstat(1:6).eq.'APPEND')) then
            ostat = 'unknown'
            opos = 'append'
         else
            write(*,*) ' SWIFT ERROR: in io_write_frame_xv8: '
            write(*,*) '     Invalid fopenstat: '//trim(fopenstat)
            call util_exit(1)
         endif
      else
         ostat = 'old'
         opos = 'append'
      endif

      open(unit=iu,file=trim(oname),status=trim(ostat),
     &     position=trim(opos),form='unformatted',access='stream',
     &     iostat=ierr)
      if(ierr.ne.0) then
         write(*,*) ' SWIFT ERROR: in io_write_frame_xv8: '
         write(*,*) '     Could not open binary output file: '//
     &        trim(oname)
         call util_exit(1)
      endif
      i1st = 1

c...  active test particles, in increasing order
      nleft4 = 0
      do i=1,ntp
         if(istat(i,1).eq.0) then
            nleft4 = nleft4 + 1
            idx(nleft4) = i
         endif
      enddo

      nbod4 = nbod

c...  header, masses, planets, test particles
      write(iu) time,nstep,nbod4,nleft4
      write(iu) (mass(i),i=1,nbod)
      write(iu) (xh(i),yh(i),zh(i),vxh(i),vyh(i),vzh(i),i=2,nbod)
      write(iu) (idx(j),j=1,nleft4)
      write(iu) (xht(idx(j)),yht(idx(j)),zht(idx(j)),
     &     vxht(idx(j)),vyht(idx(j)),vzht(idx(j)),j=1,nleft4)

      close(iu)
      return
      end      ! io_write_frame_xv8
c-----------------------------------------------------------------------
