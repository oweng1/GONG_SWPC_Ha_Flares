program gong_swpc_flr_confmat
    implicit none
    
    type swpcgongfc
        character(len=2) :: siteabr
        character(len=:),allocatable :: sitename
        integer :: n
        character(len=2),allocatable,dimension(:) :: swpcclass
        character(len=2),allocatable,dimension(:) :: gongclass
    end type
    
    character(len=1024) :: resultspath,plotpath
    integer,dimension(6) :: nswpc
    type(swpcgongfc),allocatable,dimension(:) :: sgfc
    character(len=2),dimension(15),parameter :: cls=(/ '0F','0N','0B', &
                                                       '1F','1N','1B', &
                                                       '2F','2N','2B', &
                                                       '3F','3N','3B', &
                                                       '4F','4N','4B' /)
                                             
    character(len=2),dimension(6),parameter :: siteabr=(/ 'BB','CT','LE','ML','TD','UD' /)
    character(len=12),dimension(6),parameter :: sitename=(/ 'Big Bear    ', &
                                                            'Cerro Tololo', &
                                                            'Learmonth   ', &
                                                            'Mauna Loa   ', &
                                                            'Teide       ', &
                                                            'Udaipur     ' /)
    
    call loadconfig()
    call loaddata()
    call swpc_gong_flr_match_numbers()
    call confusion_matrix()
    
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
        logical :: exist
        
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
            if (trim(fld)=='resultspath') then
                resultspath=trim(value)
            elseif (trim(fld)=='plotpath') then
                plotpath=trim(value)
            end if
        end do
        close(unit)
        
        inquire(file=plotpath,exist=exist)
        if (.not.exist) call execute_command_line('mkdir -p ' // trim(plotpath))
    end subroutine
    
    function getclassindex(c) result(r)
        character(len=*),intent(in) :: c
        integer :: r
        integer :: i
        
        r=0
        do i=1,15
            if (c==cls(i)) then
                r=i
                exit
            end if
        end do
    end function
    
    subroutine loaddata()
        integer :: i,j
        character(len=1024) :: file
        integer :: unit,es
        character(len=150) :: line 
        double precision :: d
        character(len=2) :: sc,gc
        
        nswpc=0
        if (allocated(sgfc)) deallocate(sgfc)
        allocate(sgfc(6))
        
        
        do i=1,6
            sgfc(i)%n=0
            sgfc(i)%sitename=trim(sitename(i))
            sgfc(i)%siteabr=siteabr(i)
            file=trim(resultspath) // siteabr(i) // "/text/" // siteabr(i) // "_results.txt"
            open(newunit=unit,file=file,action='read')
            do
                read(unit,'(A)',iostat=es) line
                if (es/=0) exit
                nswpc(i)=nswpc(i)+1
                if (len_trim(line)>=97) then
                    read(line(92:95),'(F6.2)') d
                    if (d<5.d0) then
                        sgfc(i)%n=sgfc(i)%n+1
                        sc=line(32:33)
                        gc=line(87:88)
                        if (sc(1:1)=='S') sc(1:1)='0'
                        if (sc(2:2)=='1') sc(2:2)='N'
                        if (sgfc(i)%n==1) then
                            sgfc(i)%swpcclass=(/sc/)
                            sgfc(i)%gongclass=(/gc/)
                        else
                            sgfc(i)%swpcclass=[sgfc(i)%swpcclass,sc]
                            sgfc(i)%gongclass=[sgfc(i)%gongclass,gc]
                        end if
                    end if
                end if
            end do
            close(unit)
        end do
    end subroutine

    subroutine swpc_gong_flr_match_numbers()
        character(len=1024) :: tablelatexfile,tabletextfile
        integer :: latexunit,textunit
        integer :: i
        character(len=5) :: pstr
        
        tablelatexfile=trim(plotpath) // 'swpc_gong_flr_match_numbers_latextable.txt'
        tabletextfile=trim(plotpath) // 'swpc_gong_flr_match_numbers_texttable.txt'
        
        open(newunit=latexunit,file=tablelatexfile,action='write')
        open(newunit=textunit,file=tabletextfile,action='write')
        
        write(latexunit,'("\begin{table}")')
        write(latexunit,'("\caption{SWPC and GONG H\textalpha\ flare location matches for 2010 to 2025. ")',advance="no")
        write(latexunit,'("The SWPC column is the number of flares that occured for which there is a GONG ")',advance="no")
        write(latexunit,'("image and the GONG Matches column is the number of GONG flares that occured. ")',advance="no")
        write(latexunit,'("within 5 degrees heliographic degrees of the SWPC flares at the same time.")',advance="no")
        write(latexunit,'("\% Matches is the percent matches of GONG to SWPC flares.}")')
        write(latexunit,'("\label{tab:percentswpcgongmatches}")')
        write(latexunit,'("\begin{tabular}{c | r r r}")')
        write(latexunit,'("\hline")')
        write(latexunit,'("Site & SWPC Flares & GONG Flares & \% Matches \\")')  
        write(latexunit,'("\hline")')
        
        write(textunit,'("#Site SWPC_Flares GONG_Flares %_Matches")')
        
        do i=1,6
            write(pstr,'(F5.1)') 100.d0*dble(sgfc(i)%n)/dble(nswpc(i))
            write(latexunit,'(A,2(" & ",I0)," & ",A," \\")') sgfc(i)%sitename,nswpc(i),sgfc(i)%n,trim(adjustl(pstr))
            write(textunit,'(A,2(TR1,I0),TR1,A)') sgfc(i)%siteabr,nswpc(i),sgfc(i)%n,pstr
        end do
        
        write(latexunit,'("\hline")')
        write(latexunit,'("\end{tabular}")')
        write(latexunit,'("\end{table}")')
        close(latexunit)
        close(textunit)
    end subroutine
    
    subroutine confusion_matrix()
        integer :: i,j,k,s,g
        double precision,dimension(15,15) :: event
        double precision :: sm
        character(len=1024),dimension(6) :: datafile
        character(len=1024) :: plotfile,pngfile,pdffile
        integer :: unit
        
        plotfile=trim(plotpath) // 'confmat.plt'
        pngfile=trim(plotpath) // 'swpc_gong_confmat.png'
        pdffile=trim(plotpath) // 'swpc_gong_confmat.pdf'
        
        do i=1,6
            event=0.d0
            do j=1,sgfc(i)%n
                s=getclassindex(sgfc(i)%swpcclass(j))
                g=getclassindex(sgfc(i)%gongclass(j))
                event(s,g)=event(s,g)+1.d0
            end do
            
            do j=1,15
                sm=dble(sum(event(j,:)))
                if (sm>0.d0) then
                    event(j,:)=event(j,:)/sm
                end if
            end do
            
            datafile(i)=trim(plotpath) // 'SWPC_' // sgfc(i)%siteabr // '_confmat.txt'
            open(newunit=unit,file=datafile(i),action='write')
            do j=1,15
                write(unit,'(F5.3,14(TR1,F5.3))') (event(j,k),k=1,15)
            end do
            close(unit)
        end do
        
        open(newunit=unit,file=plotfile,action='write')
        do i=1,2
            write(unit,'("reset")')
            if (i==1) then
                print *,trim(pngfile)
                write(unit,'("set term pngcairo size 1000,1600 enhanced")')
                write(unit,'(3A)') "set output '",trim(pngfile),"'"
            else
                print *,trim(pdffile)
                write(unit,'("set term pdfcairo size 7.5,9 enhanced")')
                write(unit,'(3A)') "set output '",trim(pdffile),"'"
            end if
            
            write(unit,'(A)') "set multiplot layout 3,2 margins 0.10, 0.88, 0.08, 0.93 spacing 0.08, 0.08 title " // &
                "'SWPC vs GONG H_α flare class confusion matrices'"
            write(unit,'("set palette functions 1-gray, 1-gray, 1")')
            write(unit,'("set cbrange [0:1]")')
            if (i==1) write(unit,'("set size ratio 1")')
            write(unit,'("set xrange [-0.5: 14.5]")')
            write(unit,'("set yrange [14.5: -0.5]")')
            write(unit,'("unset colorbox")')
            write(unit,'("do for [i=0:13] {")')
            write(unit,'(A)') "set arrow from first (i+0.5), graph 0 to first (i+0.5), graph 1 front nohead lc rgb 'black'"
            write(unit,'("}")')
            write(unit,'("do for [i=0:13] {")')
            write(unit,'(A)') "set arrow from graph 0, first (i+0.5) to graph 1, first (i+0.5) front nohead lc rgb 'black'"
            write(unit,'("}")')
            write(unit,'("unset key")')
            write(unit,'(A)',advance='no') "set xtics ( '0F' 0,'0N' 1,'0B' 2,'1F' 3,'1N' 4,'1B' 5,'2F' 6,'2N' 7,'2B' 8,'3F' 9,"
            write(unit,'(A)') "'3N' 10,'3B' 11,'4F' 12,'4N' 13,'4B' 14 )"
            write(unit,'(A)',advance='no') "set ytics ( '0F' 0,'0N' 1,'0B' 2,'1F' 3,'1N' 4,'1B' 5,'2F' 6,'2N' 7,'2B' 8,'3F' 9,"
            write(unit,'(A)') "'3N' 10,'3B' 11,'4F' 12,'4N' 13,'4B' 14 )"
            write(unit,'(A)') "set ylabel 'SWPC Flare Class'"
            
            do j=1,6
                if (j==6) then
                    write(unit,'("set colorbox user origin 0.91, 0.3 size 0.025, 0.39")')
                    write(unit,'(A)') "set cblabel 'Fraction'"
                end if
                write(unit,'(3A)') "set title '",sgfc(j)%sitename,"'"
                write(unit,'(3A)') "set xlabel '",sgfc(j)%sitename," Flare Class'"
                write(unit,'(3A)',advance='no') "plot '",trim(datafile(j)),"' matrix with image,'' matrix "
                write(unit,'(A)',advance='no') "using 1:2:($3 == 0 ? '' : sprintf('%.2f', $3)) with labels rotate by 45 "
                write(unit,'(3A)') "tc rgb 'black' center font ',8'"
            end do
            write(unit,'("unset multiplot")')
        end do
        close(unit)
        call execute_command_line("gnuplot " // trim(plotfile))
    end subroutine
end program



