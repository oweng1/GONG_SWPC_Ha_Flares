program ha_afwa_gong_pk_comp
    use readgong                !functions to process gong images
    use anglefuncs              !special angular functions and angle unit conversions
    use timefuncs               !time functions
    implicit none
    
    type flare
        !GONG flare type
        character(len=:),allocatable :: site                            !site where the flare was observed
        type(time) :: tm                                                !peak time of the flare
        double precision :: lat,lon,area                                !heliographic latitude and longitude of the flare, area of the flare in millionths of the hemisphere
        integer :: intensity                                            !flare intensity
        character :: importance,brightness                              !flare importance class (0-4), flare brightness class (F, N, B)
        double precision,dimension(0:63) :: histogram                   !flare histogram data
        double precision,allocatable,dimension(:,:) :: image            !array containing the flare image 
    end type
    
    type event
        !SWPC flare report
        type(time) :: tm                                                !flare peak time                                              
        double precision :: lat,lon                                     !flare heliographic latitiude and longitude 
        character :: importance,brightness                              !flare importance and brightness
        character(len=4) :: rgn                                         !flare region number
    end type
    
    type(gong) :: g
    
    character(len=1024) :: eventpath                                    !path where the SWPC files are located
    character(len=1024) :: gongpath                                     !path where GONG fits files are located
    character(len=1024) :: resultspath                                  !text file for results
    character(len=1024) :: temppath                                     !temporay file storage
    character(len=1024) :: areafile                                     !file that contains flare area comparisons between GONG sites
    character(len=1024) :: intensityfile                                !file that contains flare intensity comparisons between GONG sites
    
    integer :: ne                                                       !number of SWPC H-alpha flare events
    type(event),allocatable,dimension(:) :: events                      !list of SWPC H-alpha flare events
    type(time) :: startdt,enddt                                         !start and end of data set
    !GONG site abrievations
    character(len=2),dimension(6),parameter :: siteabr=(/  'BB', &      !Big Bear
                                                           'CT', &      !Cerro Tololo
                                                           'LE', &      !Learmonth
                                                           'ML', &      !Mauna Loa
                                                           'TD', &      !Teide
                                                           'UD' /)      !Udaipur

    
    call loadconfig()                                                   !load configuration file
    print *,trim(eventpath)
    print *,trim(startdt%iso())
    print *,trim(enddt%iso())
    
    call writeareainthdr()                                              !create headers for area and intensity files
    call load_event_flares()                                            !load the SWPC H-alpha events
    print *,ne                                                          !display the number of events found
    
    call process()                                                      !process the GONG images
    
    if (allocated(events)) deallocate(events)
    
contains
    subroutine loadconfig()
        !this subroutine extracts paths and start and end times from a config file
        
        character(len=1024) :: configfile
        integer :: unit
        integer :: es
        character(len=100) :: fld
        character(len=1024) :: value
        character(len=2048) :: line
        integer :: p
        integer,dimension(7) :: tv
        integer :: i
        
        call get_command_argument(1,configfile)
        
        open(newunit=unit,file=configfile,action='read')
        
        do
            read(unit,'(A)',iostat=es) line
            print*,trim(line)
            if (es/=0) exit
            p=index(line,'=')
            if (p<2) cycle
            fld=line(1:p-1)
            value=line(p+1:len_trim(line))
            if (trim(fld)=='eventpath') then
                eventpath=trim(value)
            elseif (trim(fld)=='gongpath') then
                gongpath=trim(value)
            elseif (trim(fld)=='resultspath') then
                resultspath=trim(value)
                areafile=trim(resultspath) // 'gongflareareacomp.txt'               !GONG area comparison file
                intensityfile=trim(resultspath) // 'gongflareintensitycomp.txt'      !GONG intensity comparison file
            elseif (trim(fld)=='temppath') then
                temppath=trim(value)
             elseif (trim(fld)=='plotpath') then
                plotpath=trim(value)
            elseif (trim(fld)=='startdt') then
                read(value(1:10),'(I4,2(TR1,I2))') (tv(i),i=1,3)
                tv(4:7)=0
                startdt=time(values=tv)
            elseif (trim(fld)=='enddt') then
                read(value(1:10),'(I4,2(TR1,I2))') (tv(i),i=1,3)
                tv(4:7)=0
                enddt=time(values=tv)
            end if
        end do
        close(unit)
    end subroutine
    
    subroutine writeareainthdr()
        !This  subroutine writes the headers for the GONG flare areas and intensities
        
        integer :: unit                                                 !unit number for files
        integer :: i                                                    !counting variable
        logical :: exist                                                !holds if path exists
        
        inquire(file=resultspath,exist=exist)                           !check to see if the resultspath exists
        if (.not.exist) call execute_command_line('mkdir -p ' // trim(resultspath))     !create path if it does not exist
        open(newunit=unit,file=areafile,action='write')                 !open the areafile
        write(unit,'(A2,5(TR1,A2))') (siteabr(i),i=1,6)                 !write the header (site designations)
        close(unit)                                                     !close the file
        open(newunit=unit,file=intensityfile,action='write')            !open the intensityfile
        write(unit,'(A2,5(TR1,A2))') (siteabr(i),i=1,6)                 !write the header (site designations)
        close(unit)                                                     !close the file
    end subroutine
    
    function getsiteindex(s) result(r)
        character(len=*),intent(in) :: s
        
        integer :: r
        integer :: i
        
        r=0
        do i=1,6
            if (trim(s)==siteabr(i)) then
                r=i
                exit
            end if
        end do
    end function
    
    function eventfromline(dt,line) result(r)
        type(time),intent(in) :: dt
        character(len=*) :: line
        type(event) :: r
        
        integer :: h,m,lat,lon
        character :: ns,ew
        
        if (line(19:24)=='////') then
            read(line(12:15),'(2I2)') h,m
        else
            read(line(19:22),'(2I2)') h,m
        end if
        read(line,'(TR48,2(A1,I2),TR4,2A1,TR16,A4)') ns,lat,ew,lon,r%importance,r%brightness,r%rgn
        r%lat=radians(dble(lat))
        r%lon=radians(dble(lon))
        if (ns=='S') r%lat=-r%lat
        if (ew=='E') r%lon=-r%lon
        r%tm=dt+dble(h)/24.d0+dble(m)/1440.d0
    end function
    
    subroutine load_event_flares()
        type(time) :: d
        integer :: unit,es
        character(len=1024) :: file
        character(len=100) :: line
        !integer :: i
        
        ne=0
        if (allocated(events)) deallocate(events)
        
        d=startdt
        do while (d<=enddt)
            write(file,'(2A,"_events/",A,"events.txt")') trim(eventpath),d%to_str('%Y'),d%to_str('%Y%m%d')
            open(newunit=unit,file=file,action='read',iostat=es)
            if (es==0) then
                do while (es==0)
                    read(unit,'(A)',iostat=es) line
                    if (es/=0) exit
                    if (len_trim(line)==0) cycle
                    if (line(1:1)=='#' .or. line(1:1)==':') cycle
                    if (index(line,'FLA')>1 .and. line(49:52)/='////') then
                        if (ne==0) then
                            ne=1
                            events=(/ eventfromline(d,line) /)
                        else
                            ne=ne+1
                            events=[events,eventfromline(d,line)]
                        end if
                    end if
                end do
                close(unit)
            end if
            d=d+1.d0
        end do
        
        !do i=1,ne
        !    write(*,'(A)') event2str(events(i))
        !end do
    end subroutine
    
    function event2str(e) result(r)
        type(event),intent(in) :: e
        
        character(len=38) :: r
        
        write(r,'(A19,TR1,A10,TR1,2A1,TR1,A4)') e%tm%to_str('%Y-%m-%dT%H:%M:%S'),latlon2str(e%lat,e%lon),e%importance, &
            e%brightness,e%rgn
            
    end function
    
    subroutine getgongfiles(tm,nfiles,files)
        type(time),intent(in) :: tm
        integer,intent(out) :: nfiles
        character(len=*),intent(out),allocatable,dimension(:) :: files
        character(len=1024) :: f,listfile,line
        integer :: unit,es,i
        
        nfiles=0
        if (allocated(files)) deallocate(files)
        
        listfile=trim(temppath) // 'list.txt'
        write(f,'(2A,"*")') trim(gongpath),tm%to_str('%Y%m/%Y%m%d/%Y%m%d%H%M')
        call execute_command_line("ls " // trim(f) // " > " // trim(listfile),exitstat=es)
        
        if (es==0) then
            open(newunit=unit,file=listfile,action='read')
            do
                read(unit,'(A)',iostat=es) line
                if (es/=0) exit
                nfiles=nfiles+1
            end do
            
            rewind(unit)
            
            allocate(files(nfiles))
            do i=1,nfiles
                read(unit,'(A)',iostat=es) files(i)
            end do
            
            close(unit,status='delete')
        else
             open(newunit=unit,file=listfile,action='read',iostat=es)
             if (es==0) close(unit,status='delete')
        end if
    end subroutine
    
    subroutine writeoutput(e,nf,f,area,intensity)
        type(event),intent(in) :: e
        integer,intent(in) :: nf
        type(flare),intent(in),dimension(:) :: f
        double precision,intent(inout),dimension(:) :: area
        integer,intent(inout),dimension(:) :: intensity
        double precision :: d,dist
        character(len=1024) :: textfile
        logical :: exist
        integer :: unit
        integer :: i,closest
        character(len=6) :: str
        integer :: s
        
        textfile=trim(resultspath) // trim(g%siteabr) // "/text/" 
        inquire(file=textfile,exist=exist)
        if (.not.exist) call execute_command_line("mkdir -p " // trim(textfile))
        textfile=trim(textfile) // trim(g%siteabr) // "_results.txt"
        
        inquire(file=textfile,exist=exist)
        if (exist) then
            open(newunit=unit,file=textfile,action='write',position='append')
        else
            open(newunit=unit,file=textfile,action='write')
        end if
        
        write(unit,fmt='(A," | ")',advance='no') event2str(e)
        if (nf==0) then
            write(unit,fmt='("")')
            closest=1
            close(unit)
        else
            if (nf==1) then
                closest=1
                dist=angulardistance(e%lat,e%lon,f(1)%lat,f(1)%lon)
            else
                dist=999.d0
                do i=1,nf
                    d=angulardistance(e%lat,e%lon,f(i)%lat,f(i)%lon)
                    if (d<dist) then
                        dist=d
                        closest=i
                    end if
                end do
            end if
            s=getsiteindex(f(closest)%site)
            if (degrees(dist)<5.d0) then
                area(s)=f(closest)%area
                intensity(s)=f(closest)%intensity
            else
                area(s)=0.d0
                intensity(s)=0
            end if
            
            write(str,'(F6.2)') degrees(dist)
            do i=1,5
                if (str(i:i)==' ') str(i:i)='0'
            end do
            write(unit,fmt='(A," | ",A6)',advance='no') trim(flare2str(f(closest))),str
            close(unit)
            call flareplot(f(closest))
        end if
    end subroutine
    
    subroutine writeareaintdata(area,intensity)
        double precision,intent(in),dimension(:) :: area
        integer,intent(in),dimension(:) :: intensity
        
        integer :: unit,i
        
        if (any(area>0.d0)) then
            open(newunit=unit,file=areafile,action='write',position='append')
            write(unit,'(F8.2,5(TR1,F8.2))') (area(i),i=1,6)
            close(unit)
            open(newunit=unit,file=intensityfile,action='write',position='append')
            write(unit,'(I2,5(TR1,I2))') (intensity(i),i=1,6)
            close(unit)
        end if
    end subroutine
    
    subroutine process()
        integer :: i,j,k
        integer :: nfiles
        character(len=1024),allocatable,dimension(:) :: files
        character(len=1024) :: gongfile
        logical :: good
        integer :: nf
        type(flare),allocatable,dimension(:) :: f
        double precision,dimension(6) :: area
        integer,dimension(6) :: intensity
        
        gongfile=trim(temppath) // 'temp.fits'
        do i=1,ne
            area=0.d0
            intensity=0
            print *,'Processing event ',event2str(events(i))
            call getgongfiles(events(i)%tm,nfiles,files)
            if (nfiles==0) cycle
            do j=1,nfiles
                call gethafpack(trim(files(j)),gongfile,good)
                write(*,'(A,TR4,L1)') trim(files(j)),good
                if (good) then
                    if (getsiteindex(g%siteabr)>0) then
                        call findflares(nf,f)
                        call writeoutput(events(i),nf,f,area,intensity)
                        if (nf>0) then
                            do k=1,nf
                                call flarecleanup(f(k))
                            end do
                        end if
                        if (allocated(f)) deallocate(f)
                        nf=0
                    end if
                    call g%cleanup()
                end if
            end do
            
            call writeareaintdata(area,intensity)                
            nfiles=0
            if (allocated(files)) deallocate(files)
        end do
    end subroutine
    
    subroutine gethafpack(fpackfile,tempfile,success)
        character(len=*),intent(in) :: fpackfile
        character(len=*),intent(in) :: tempfile
        logical,intent(out) :: success
        
        integer :: es
        integer :: unit
        
        call g%cleanup()
        success=.false.
        call execute_command_line('funpack -O ' // trim(tempfile) // ' ' // trim(fpackfile),exitstat=es)
        
        if (es/=0) return
        
        g=gong(tempfile)
        if (allocated(g%inimg)) success=.true.
        
        open(newunit=unit,file=tempfile,action='read',iostat=es)
        if (es==0) close(unit=unit,status='delete')
    end subroutine
    
    recursive subroutine groupflarepix(fpix,done,n,xpix,ypix,x,y)
        logical,intent(in),dimension(:,:) :: fpix
        logical,intent(inout),dimension(:,:) :: done
        integer,intent(inout) :: n
        integer,intent(inout),dimension(:) :: xpix,ypix
        integer,intent(in) :: x,y
        
        integer :: i,j,start,finish
        
        if (n==100000) return
        
        do i=x,1,-1
            if (.not.fpix(i,y)) exit
            start=i
        end do
        
        do i=x,g%xsize
            if (.not.fpix(i,y)) exit
            finish=i
        end do
        
        do i=start,finish
            done(i,y)=.true.
            n=n+1
            xpix(n)=i
            ypix(n)=y
            if (n==100000) exit
        end do
        
        if (n==100000) return
        
        do j=y-1,y+1,2
            if (j>0 .and. j<=g%xsize) then
                do i=start,finish
                    if (.not.done(i,j) .and. fpix(i,j)) call groupflarepix(fpix,done,n,xpix,ypix,i,j)
                    if (n==100000) exit
                end do
            end if
            if (n==100000) exit
        end do
    end subroutine
    
    subroutine findadjflares(fpix,done,n,xpix,ypix)
        logical,intent(in),dimension(:,:) :: fpix
        logical,intent(inout),dimension(:,:) :: done
        integer,intent(inout) :: n
        integer,intent(inout),dimension(:) :: xpix,ypix
        
        integer :: i,j,k
        integer :: minx,maxx,miny,maxy
        integer :: prevn
        
        do
            prevn=n
            do k=1,prevn
                if (any(.not.fpix(xpix(k)-1:xpix(k)+1,ypix(k)-1:ypix(k)+1))) then
                    minx=xpix(k)-100
                    if (minx<1) minx=1
                    maxx=xpix(k)+100
                    if (maxx>g%xsize) maxx=g%xsize
                    do i=minx,maxx
                        miny=ypix(i)-100
                        if (miny<1) miny=1
                        maxy=ypix(i)+100
                        if (maxy>g%ysize) maxy=g%ysize
                        do j=miny,maxy
                            if (fpix(i,j) .and. .not.done(i,j) .and. g%rvpix(i,j)<0.99d0 .and. angulardistance(g%latpix(i,j), &
                                g%lonpix(i,j),g%latpix(i,j),g%lonpix(xpix(k),ypix(k)))<radians(5.d0)) then
                                call groupflarepix(fpix,done,n,xpix,ypix,i,j)
                            end if
                            if (n==100000) exit
                        end do
                        if (n==100000) exit
                    end do
                end if
                if (n==100000) exit
            end do
            
            if (prevn==n) exit
        end do
    end subroutine
    
    function formatpos(num,hem) result(r)
        double precision,intent(in) :: num
        character(len=*),intent(in) :: hem
        
        character(len=5) :: r
        character(len=4) :: str
        character :: c
        integer :: i
        
        if (hem=='ns') then
            if (num<0.d0) then
                c='S'
            else
                c='N'
            end if
        elseif (hem=='ew') then
            if (num<0.d0) then
                c='E'
            else
                c='W'
            end if
        else
            r=''
            return
        end if
        
        write(str,'(F4.1)') abs(degrees(num))
        do i=1,4
            if (str(i:i)==' ') str(i:i)='0'
        end do
        
        r=c // str
    end function
    
    function latlon2str(lat,lon) result(r)
        double precision,intent(in) :: lat,lon
        
        character(len=10) :: r
        
        r=formatpos(lat,'ns') // formatpos(lon,'ew')
    end function
        
    function flare2str(f) result(r)
        type(flare),intent(in) :: f
        
        character(len=47) :: r
        
        write(r,'(A2,TR1,A19,TR1,A10,TR1,F7.2,TR1,I2,TR1,2A1)') f%site,f%tm%to_str('%Y-%m-%dT%H:%M:%S'),latlon2str(f%lat,f%lon), &
            f%area,f%intensity,f%importance,f%brightness
    end function
    
    subroutine flareplot(f)
        type(flare),intent(in) :: f
        
        integer :: unit
        integer i,j
        character(len=1024) :: title,histfile,imgfile,plotfile,pngfile,pdffile,tpath
        logical :: exist
        
        plotfile=trim(temppath) // "plot.txt"
        
        histfile=trim(resultspath) // trim(f%site) // "/histogram/" // f%tm%to_str('%Y') // "/"
        inquire(file=histfile,exist=exist)
        if (.not.exist) call execute_command_line("mkdir -p " // trim(histfile))
        histfile=trim(histfile) // trim(f%site) // "_" // f%tm%to_str('%Y%m%d%H%M%S') // "_" // latlon2str(f%lat,f%lon) // &
            "_" // f%importance // f%brightness // "_histogram.txt"
        
        imgfile=trim(resultspath) // trim(f%site) // "/image/" // f%tm%to_str('%Y') // "/"
        inquire(file=imgfile,exist=exist)
        if (.not.exist) call execute_command_line("mkdir -p " // trim(imgfile))
        imgfile=trim(imgfile) // trim(f%site) // "_" // f%tm%to_str('%Y%m%d%H%M%S') // "_" // latlon2str(f%lat,f%lon) // &
            "_" // f%importance // f%brightness // "_image.txt"
            
        tpath=trim(resultspath) // trim(f%site) // "/plot/" // f%tm%to_str('%Y') // "/"
        inquire(file=tpath,exist=exist)
        if (.not.exist) call execute_command_line("mkdir -p " // trim(tpath))
        pngfile=trim(tpath) // trim(f%site) // "_" // f%tm%to_str('%Y%m%d%H%M%S') // "_" // latlon2str(f%lat,f%lon) // &
            "_" // f%importance // f%brightness // "_plot.png"
        pdffile=trim(tpath) // trim(f%site) // "_" // f%tm%to_str('%Y%m%d%H%M%S') // "_" // latlon2str(f%lat,f%lon) // &
            "_" // f%importance // f%brightness // "_plot.pdf"
        
        
        open(newunit=unit,file=histfile,action='write')
        do i=0,63
            write(unit,'(I2,TR1,F7.2)') i,f%histogram(i)
        end do
        close(unit)
        
        open(newunit=unit,file=imgfile,action='write')
        do j=1,513
            do i=1,513
                write(unit,'(TR1,F5.3)',advance='no') f%image(i,j)
            end do
            write(unit,fmt=*)
        end do
        close(unit)
        
        write(title,'(A2,TR1,A19,TR1,A10,TR1,2A1)') f%site,f%tm%to_str('%Y-%m-%dT%H:%M:%S'),latlon2str(f%lat,f%lon), &
            f%importance,f%brightness
        open(newunit=unit,file=plotfile,action='write')
        
        do i=1,2
            write(unit,'("reset")')
            if (i==1) then
                write(unit,'("set term pngcairo size 1200,600 enhanced")')
                write(unit,'(3A)') "set output '",trim(pngfile),"'"
            else
                write(unit,'("set term pdfcairo size 10,5 enhanced")')
                write(unit,'(3A)') "set output '",trim(pdffile),"'"
            end if
                
            write(unit,'(3A)') "set multiplot layout 1,2 title '",trim(title),"'"
         
            write(unit,'(A)') "set title '(a) Histogram'"
            write(unit,'(A)') "set xlabel 'Brightness'"
            write(unit,'(A)') "set ylabel 'Area'"
            write(unit,'(A)') "set style fill solid 1.0"
            write(unit,'(A)') "set yrange [0.1:100000]"
            write(unit,'(A)') "set xrange [0:63]"
            write(unit,'(A)') "set xdata"
            write(unit,'(A)') "set format x"
            write(unit,'(A)') "set xtics norotate"
            write(unit,'(A)') "set logscale y"
            write(unit,'(A)') "set arrow 1 from first 16, first 0.1 to first 16, first 100000 front nohead lc rgb 'black'"
            write(unit,'(A)') "set arrow 2 from first 26, first 0.1 to first 26, first 100000 front nohead lc rgb 'black'"
            write(unit,'(A)') "set arrow 3 from first 36, first 0.1 to first 36, first 100000 front nohead lc rgb 'black'"
            write(unit,'(A)') "set arrow 4 from first 10, first 0.1 to first 10, first 100000 front nohead lc rgb 'black'"
            write(unit,'(A)') "set label 1 'F' at first 16, first 100000 offset 0.25,-1 left front tc rgb 'black'"
            write(unit,'(A)') "set label 2 'N' at first 26, first 100000 offset 0.25,-1 left front tc rgb 'black'"
            write(unit,'(A)') "set label 3 'B' at first 36, first 100000 offset 0.25,-1 left front tc rgb 'black'"
            write(unit,'(A)') "set label 4 'BG' at first 10, first 100000 offset 0.25,-1 left front tc rgb 'black'"
            write(unit,'(3A)') "plot '",trim(histfile),"' with boxes notitle lc rgb 'red'"
            
            write(unit,'(A)') "unset arrow"
            write(unit,'(A)') "unset label"
            write(unit,'(A)') "set title '(b) Image'"
            write(unit,'(A)') "unset xlabel"
            write(unit,'(A)') "unset ylabel"
            write(unit,'(A)') "unset border"
            write(unit,'(A)') "unset xtics"
            write(unit,'(A)') "unset ytics"
            write(unit,'(A)') "unset yrange"
            write(unit,'(A)') "unset xrange"
            write(unit,'(A)') "unset logscale y"
            write(unit,'(A)') "set cbrange [0:2.5]"
            write(unit,'(A)') "set palette gray"
            write(unit,'(A)') "set size square"
            write(unit,'(3A)') "plot '",trim(imgfile),"' matrix with image notitle"
            
            write(unit,'(A)') "unset multiplot"
        end do
        close(unit)
        call execute_command_line("gnuplot " // plotfile)
        open(newunit=unit,file=plotfile,action='read')
        close(unit,status='delete')
        !call execute_command_line("gzip " // trim(imgfile))
    end subroutine
    
    subroutine flarecleanup(f)
        type(flare),intent(inout) :: f
        
        if (allocated(f%site)) deallocate(f%site)
        if (allocated(f%image)) deallocate(f%image)
    end subroutine
    
    subroutine processflare(nf,f,fpix,n,xpix,ypix)
        integer,intent(inout) :: nf
        type(flare),intent(inout),allocatable,dimension(:) :: f
        logical,intent(in),dimension(:,:) :: fpix
        integer,intent(in) :: n
        integer,intent(in),dimension(:) :: xpix,ypix
        
        integer :: i,j,p,k,l
        type(flare) :: tf
        logical,allocatable,dimension(:,:) :: tfpix
        integer :: minx,maxx,miny,maxy,width,height,cx,cy
        double precision :: sumarea
        
        allocate(tf%image(513,513),source=0.d0)
        tf%histogram=0.d0
        tf%area=0.d0
        tf%lat=0.d0
        tf%lon=0.d0
        
        do i=1,n
            tf%area=tf%area+g%areapix(xpix(i),ypix(i))
            tf%lat=tf%lat+g%latpix(xpix(i),ypix(i))*g%areapix(xpix(i),ypix(i))
            tf%lon=tf%lon+g%lonpix(xpix(i),ypix(i))*g%areapix(xpix(i),ypix(i))
        end do
        
        if (tf%area<10.d0) return
        tf%lat=tf%lat/tf%area    
        tf%lon=tf%lon/tf%area
        
        tfpix=fpix
        do i=1,n
            tfpix(xpix(i),ypix(i))=.false.
        end do
        
        minx=minval(xpix(1:n))
        maxx=maxval(xpix(1:n))
        miny=minval(ypix(1:n))
        maxy=maxval(ypix(1:n))
        
        width=1+maxx-minx
        height=1+maxy-miny
        cx=(minx+maxx)/2
        cy=(miny+maxy)/2
        
        if (width<25) width=25
        if (height<25) height=25
        
        minx=cx-width
        if (minx<1) minx=1
        maxx=cx+width
        if (maxx>g%xsize) maxx=g%xsize
        
        miny=cy-height
        if (miny<1) miny=1
        maxy=cy+height
        if (maxy>g%ysize) maxy=g%ysize
        
        do i=minx,maxx
            do j=miny,maxy
                if (.not.tfpix(i,j)) then
                    p=int(g%lcimg(i,j)*10.d0)
                    if (p<0) p=0
                    if (p>63) p=63
                    tf%histogram(p)=tf%histogram(p)+g%areapix(i,j)
                end if
            end do
        end do
        
        deallocate(tfpix)
        
        sumarea=0.d0
        do i=63,0,-1
            sumarea=sumarea+tf%histogram(i)
            if (sumarea>10.d0) then
                tf%intensity=i
                exit
            end if
        end do
        
        if (tf%area>10.d0 .and. tf%area<=100.d0) then
            tf%importance='0'
        elseif (tf%area>100.d0 .and. tf%area<=250.d0) then
            tf%importance='1'
        elseif (tf%area>250.d0 .and. tf%area<=600.d0) then
            tf%importance='2'
        elseif (tf%area>600.d0 .and. tf%area<=1200.d0) then
            tf%importance='3'
        elseif (tf%area>1200.d0) then
            tf%importance='4'
        end if
        
        if (tf%intensity>15 .and. tf%intensity<26) then
            tf%brightness='F'
        elseif (tf%intensity>25 .and. tf%intensity<36) then
            tf%brightness='N'
        elseif (tf%intensity>35) then
            tf%brightness='B'
        end if
        
        minx=cx-256
        maxx=cx+256
        miny=cy-256
        maxy=cy+256
        k=0
        do i=minx,maxx
            k=k+1
            if (i<1 .or. i>g%xsize) then
                tf%image(k,:)=0.d0
            else
                l=0
                do j=miny,maxy
                    l=l+1
                    if (j<1 .or. j>g%ysize) then
                        tf%image(k,l)=0.d0
                    else
                        tf%image(k,l)=g%lcimg(i,j)
                    end if
                end do
            end if
        end do
        
        tf%tm=g%dateobs
        tf%site=g%siteabr
        if (nf==0) then
            nf=1
            f=(/ tf /)
        else
            nf=nf+1
            f=[f,tf]
        end if
    end subroutine
    
    subroutine findflares(nf,f)
        integer,intent(out) :: nf
        type(flare),intent(out),allocatable,dimension(:) :: f
        
        integer :: i,j
        logical,allocatable,dimension(:,:) :: fpix
        logical,allocatable,dimension(:,:) :: done
        integer :: n
        integer,allocatable,dimension(:) :: xpix,ypix
        
        nf=0
        if (allocated(f)) deallocate(f)
        
        allocate(fpix(g%xsize,g%ysize),source=.false.)
        allocate(done(g%xsize,g%ysize),source=.false.)
        allocate(xpix(100000),source=0)
        allocate(ypix(100000),source=0)
        
        nf=0
        fpix=g%rvpix<1.d0 .and. g%lcimg>=1.6d0
        
        do i=1,g%xsize
            do j=1,g%ysize
                if (fpix(i,j) .and. .not.done(i,j)) then
                    n=0
                    call groupflarepix(fpix,done,n,xpix,ypix,i,j)
                    if (n==100000) exit
                    call findadjflares(fpix,done,n,xpix,ypix)
                    if (n==100000) exit
                    call processflare(nf,f,fpix,n,xpix,ypix)
                end if
            end do
            if (n==100000) exit
        end do
        
        if (n>=100000) then
            nf=0
            if (allocated(f)) deallocate(f)
        end if
        
        if (allocated(fpix)) deallocate(fpix)
        if (allocated(done)) deallocate(done)
        if (allocated(xpix)) deallocate(xpix)
        if (allocated(ypix)) deallocate(ypix)
    end subroutine
    
end program
