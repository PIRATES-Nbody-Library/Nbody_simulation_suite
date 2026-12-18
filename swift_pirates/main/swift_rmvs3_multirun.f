c**********************************************************************
c                      SWIFT_RMVS3.F
c**********************************************************************
c
c                 INCLUDES CLOSE ENCOUNTERS
c                 To run, need 3 input files. The code prompts for
c                 the file names, but examples are :
c
c                   parameter file like       param.in
c                   planet file like          pl.in
c                   test particle file like   tp.in
c
c                 Frames and dumps are written by step count:
c                 frames every nout = nint(dtout/dt) steps, dumps every
c                 ndump = nint(dtdump/dt) steps. The time is computed as
c                 t = t0 + nstep*dt, not summed, so rounding errors do
c                 not build up and all sub-runs write frame k at the
c                 same time. gen_all_multirun chooses dt so that it
c                 divides dtout.
c                 With LFLAGS bit 1, every frame is also written as
c                 REAL*8 heliocentric positions and velocities to
c                 diro/xv8_<outfile> (io_write_frame_xv8, unit 70).
c
c Authors:  Hal Levison \& Martin Duncan
c Date:    8/25/94
c Last revision: Thomas A. Stuber, based on changes from Virginie
c                Faramaz-Gorka and Hervé Beust; since 05/27/26 tracked
c                on GitHub


      include 'swift.inc'

      real*8 xht(NTPMAX),yht(NTPMAX),zht(NTPMAX)
      real*8 vxht(NTPMAX),vyht(NTPMAX),vzht(NTPMAX)

      real*8 mass(NPLMAX),j2rp2,j4rp4
      real*8 xh(NPLMAX),yh(NPLMAX),zh(NPLMAX)
      real*8 vxh(NPLMAX),vyh(NPLMAX),vzh(NPLMAX)

      integer istat(NTPMAX,NSTAT),i1st
      integer nbod,ntp,nleft
      integer iflgchk,iub,iuj,iud,iue,iux
      integer*8 nstep,nout,ndump
      real*8 rstat(NTPMAX,NSTATR)

      real*8 t0,tstop,dt,dtout,dtdump
      real*8 t,tfrac,eoff

      real*8 rmin,rmax,rmaxu,qmin,rplsq(NPLMAX)
      logical*2 lclose

      character*256 outfile,inparfile,inplfile,intpfile,fopenstat
      character*256 diro,dirs,gname,outfile_full,xv8file


c-----
c...    Executable code

c...    print version number
      call util_version

c Get data for the run and the test particles
      write(*,*) 'Enter name of parameter data file : '
      read(*,999) inparfile
      call io_init_param_multirun(inparfile,t0,tstop,dt,dtout,dtdump,
     &     iflgchk,rmin,rmax,rmaxu,qmin,lclose,diro,dirs,gname,
     &     outfile,fopenstat)

c...    Time step must be positive (the test also catches NaN)
      if(.not.(dt.gt.0.d0)) then
         write(*,*) ' SWIFT ERROR: dt must be > 0, dt = ',dt
         call util_exit(1)
      endif

c...    Number of steps between frames
      nout = nint(dtout/dt,8)
      if(nout.lt.1) then
         write(*,*) ' SWIFT ERROR: dtout < dt'
         call util_exit(1)
      endif
      if(abs(dble(nout)*dt-dtout).gt.1.d-10*dtout) then
         write(*,*) ' SWIFT WARNING: dtout is not a multiple of dt'
         write(*,*) '   Frames are written every nout*dt = ',
     &        dble(nout)*dt,' instead of every dtout = ',dtout
      endif

c...    Number of steps between dumps
      ndump = nint(dtdump/dt,8)
      if(ndump.lt.1) then
         write(*,*) ' SWIFT ERROR: dtdump < dt'
         call util_exit(1)
      endif
      if(abs(dble(ndump)*dt-dtdump).gt.1.d-10*dtdump) then
         write(*,*) ' SWIFT WARNING: dtdump is not a multiple of dt'
         write(*,*) '   Dumps are written every ndump*dt = ',
     &        dble(ndump)*dt,' instead of every dtdump = ',dtdump
      endif
      nstep = 0

      outfile_full=trim(diro)//'/'//outfile
      xv8file=trim(diro)//'/xv8_'//trim(outfile)
      if(btest(iflgchk,0).or.btest(iflgchk,1)) then
         call system('mkdir -p "'//trim(diro)//'"')
      endif
c Prompt and read name of planet data file
      write(*,*) ' '
      write(*,*) 'Enter name of planet data file : '
      read(*,999) inplfile
  999 format(a)
      call io_init_pl(inplfile,lclose,iflgchk,nbod,mass,xh,yh,zh,
     &     vxh,vyh,vzh,rplsq,j2rp2,j4rp4)

c Get data for the run and the test particles
      write(*,*) 'Enter name of test particle data file : '
      read(*,999) intpfile
      call io_init_tp(intpfile,ntp,xht,yht,zht,vxht,vyht,
     &     vzht,istat,rstat)

c Initialize initial time
      t = t0

      iub = 20
      iuj = 30
      iud = 40
      iue = 60
      iux = 70

c...    Do the initial io write
      if(btest(iflgchk,0)) then ! bit 0 is set
         call io_write_frame(t0,nbod,ntp,mass,xh,yh,zh,vxh,vyh,vzh,
     &        xht,yht,zht,vxht,vyht,vzht,istat,outfile_full,iub,
     &        fopenstat)
      endif
c     write(*,*) 'CHECKPOINT'
      if(btest(iflgchk,1)) then ! bit 1 is set
         call io_write_frame_r(t0,nbod,ntp,mass,xh,yh,zh,vxh,vyh,vzh,
     &        xht,yht,zht,vxht,vyht,vzht,istat,outfile_full,iub,
     &        fopenstat)
         call io_write_frame_xv8(t0,nstep,nbod,ntp,mass,xh,yh,zh,vxh,
     &        vyh,vzh,xht,yht,zht,vxht,vyht,vzht,istat,xv8file,iux,
     &        fopenstat)
      endif
      if(btest(iflgchk,2)) then ! bit 2 is set
         eoff = 0.0d0
         call anal_energy_write(t0,nbod,mass,j2rp2,j4rp4,xh,yh,zh,vxh,
     &        vyh,vzh,iue,fopenstat,eoff)
      endif
      if(btest(iflgchk,3)) then ! bit 3 is set
         call anal_jacobi_write(t0,nbod,ntp,mass,xh,yh,zh,vxh,
     &        vyh,vzh,xht,yht,zht,vxht,vyht,vzht,istat,2,iuj,fopenstat)
      endif

c...    must initize discard io routine
      if(btest(iflgchk,4)) then ! bit 4 is set
         call io_discard_write(0,t,nbod,ntp,xh,yh,zh,vxh,vyh,
     &        vzh,xht,yht,zht,vxht,vyht,vzht,istat,rstat,iud,
     &        trim(diro)//'/discard.out',fopenstat,nleft)
      endif

      nleft = ntp
      i1st = 0
c***************here's the big loop *************************************
      write(*,*) ' ************** MAIN LOOP ****************** '

      do while ( (t .le. tstop) .and.
     &     ((ntp.eq.0).or.(nleft.gt.0)) )

         call rmvs3_step(i1st,t,nbod,ntp,mass,j2rp2,j4rp4,
     &        xh,yh,zh,vxh,vyh,vzh,xht,yht,zht,vxht,vyht,
     &        vzht,istat,rstat,dt)

         nstep = nstep + 1
         t = t0 + dble(nstep)*dt

         if(btest(iflgchk,4)) then ! bit 4 is set
            call discard(t,dt,nbod,ntp,mass,xh,yh,zh,vxh,vyh,vzh,
     &           xht,yht,zht,vxht,vyht,vzht,rmin,rmax,rmaxu,
     &           qmin,lclose,rplsq,istat,rstat)
            call io_discard_write(1,t,nbod,ntp,xh,yh,zh,vxh,vyh,
     &           vzh,xht,yht,zht,vxht,vyht,vzht,istat,rstat,iud,
     &           trim(diro)//'/discard.out',fopenstat,nleft)
         else
            nleft = ntp
         endif

c if it is time (every nout steps), output orb. elements,
         if(mod(nstep,nout).eq.0) then

            if(btest(iflgchk,0)) then ! bit 0 is set
               call io_write_frame(t,nbod,ntp,mass,xh,yh,zh,vxh,
     &              vyh,vzh,xht,yht,zht,vxht,vyht,vzht,istat,
     &              outfile_full,iub,fopenstat)
            endif
            if(btest(iflgchk,1)) then ! bit 1 is set
               call io_write_frame_r(t,nbod,ntp,mass,xh,yh,zh,vxh,
     &              vyh,vzh,xht,yht,zht,vxht,vyht,vzht,istat,
     &              outfile_full,iub,fopenstat)
               call io_write_frame_xv8(t,nstep,nbod,ntp,mass,xh,
     &              yh,zh,vxh,vyh,vzh,xht,yht,zht,vxht,vyht,vzht,
     &              istat,xv8file,iux,fopenstat)
            endif

         endif

c If it is time (every ndump steps), do a dump
         if(mod(nstep,ndump).eq.0) then

            tfrac = (t-t0)/(tstop-t0)
            write(*,998) t,tfrac,nleft
  998       format(' Time = ',1p1e12.5,': fraction done = ',0pf5.3,
     &           ': Number of active tp =',i4)
            call io_dump_pl(trim(diro)//'/dump_pl.dat',nbod,mass,xh,yh,
     &           zh,vxh,vyh,vzh,lclose,iflgchk,rplsq,j2rp2,j4rp4)
            call io_dump_tp(trim(diro)//'/dump_tp.dat',ntp,xht,yht,zht,
     &           vxht,vyht,vzht,istat,rstat)
            call io_dump_param_multirun(trim(diro)//'/dump_param.dat',
     &           t,tstop,dt,dtout,dtdump,iflgchk,rmin,rmax,rmaxu,qmin,
     &           lclose,dirs,gname,outfile)

            if(btest(iflgchk,2)) then ! bit 2 is set
               call anal_energy_write(t,nbod,mass,j2rp2,j4rp4,
     &              xh,yh,zh,vxh,vyh,vzh,iue,fopenstat,eoff)
            endif
            if(btest(iflgchk,3)) then ! bit 3 is set
               call anal_jacobi_write(t,nbod,ntp,mass,xh,yh,zh,vxh,
     &              vyh,vzh,xht,yht,zht,vxht,vyht,vzht,istat,2,
     &              iuj,fopenstat)
            endif

         endif

      enddo
c********** end of the big loop from time 't0' to time 'tstop'

c Do a final dump for possible resumption later

      call io_dump_pl(trim(diro)//'/dump_pl.dat',nbod,mass,xh,yh,zh,
     &     vxh,vyh,vzh,lclose,iflgchk,rplsq,j2rp2,j4rp4)
      call io_dump_tp(trim(diro)//'/dump_tp.dat',ntp,xht,yht,zht,
     &     vxht,vyht,vzht,istat,rstat)
      call io_dump_param_multirun(trim(diro)//'/dump_param.dat',
     &     t,tstop,dt,dtout,dtdump,iflgchk,rmin,rmax,rmaxu,qmin,
     &     lclose,dirs,gname,outfile)

      call util_exit(0)
      end ! swift_rmvs3.f
c---------------------------------------------------------------------
