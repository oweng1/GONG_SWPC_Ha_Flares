program create_gongflrcomp_plots
    use linalg
    implicit none
    
    type dataset
        character(len=2) :: xsiteabr
        character(len=2) :: ysiteabr
        character(len=:),allocatable :: xsitename
        character(len=:),allocatable :: ysitename
        character(len=:),allocatable :: datafile
        integer :: n
        double precision,allocatable,dimension(:) :: x
        double precision,allocatable,dimension(:) :: y
    end type
    
    character(len=2),dimension(6),parameter :: siteabr=(/ 'BB','CT','LE','ML','TD','UD' /)
    character(len=12),dimension(6),parameter :: sitename=(/ 'Big Bear    ', &
                                                            'Cerro Tololo', &
                                                            'Learmonth   ', &
                                                            'Mauna Loa   ', &
                                                            'Teide       ', &
                                                            'Udaipur     ' /)
                                                            
    character(len=2),dimension(6),parameter :: xsite=(/ 'BB','CT','TD','UD','LE','ML' /)
    character(len=2),dimension(6),parameter :: ysite=(/ 'CT','TD','UD','LE','ML','BB' /)
    character(len=1024) :: areafile,intensityfile,resultspath,plotpath
    integer :: narea,nintensity
    double precision,allocatable,dimension(:,:) :: area
    integer,allocatable,dimension(:,:) :: intensity 
    type(dataset),allocatable,dimension(:) :: areadata,intensitydata
    

    call loadconfig()
    
    call load_gong_areas()
    call create_gong_area_data()
    call plot_gong_areas_linfit()
    call plot_gong_areas_powerfit()
    
    call load_gong_intensities()
    call create_gong_intensity_data()
    call plot_gong_intensities_linfit()
    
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
                areafile=trim(resultspath) // 'gongflareareacomp.txt'               !GONG area comparison file
                intensityfile=trim(resultspath) // 'gongflareintensitycomp.txt'      !GONG intensity comparison file
            elseif (trim(fld)=='plotpath') then
                plotpath=trim(value)
            end if
        end do
        close(unit)
        
        inquire(file=plotpath,exist=exist)
        if (.not.exist) call execute_command_line('mkdir -p ' // trim(plotpath))
        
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
    
    function pstring(v) result(r)
        double precision,intent(in) :: v
        character(len=:),allocatable :: r
        character(len=9) :: s
        
        write(s,'(F6.4)') v
        s=adjustl(s)
        if (trim(s)=='0.0000') s='$<0.0001$'
        r=trim(adjustl(s))
    end function
    
    subroutine load_gong_areas()
        integer :: i,j,unit,es
        character(len=100) :: line
        
        if (allocated(area)) deallocate(area)
        narea=0
        
        open(newunit=unit,file=areafile,action='read')
        read(unit,'(A)',iostat=es) line
        do
            read(unit,'(A)',iostat=es) line
            if (es/=0) exit
            narea=narea+1
        end do
        
        rewind(unit)
        
        allocate(area(6,narea),source=0.d0)
        read(unit,'(A)',iostat=es) line
        do i=1,narea
            read(unit,'(F8.2,5(TR1,F8.2))') (area(j,i),j=1,6)
        end do
        close(unit)
    end subroutine

    subroutine create_gong_area_data()
        integer :: xsi,ysi
        integer :: i,j,unit
        logical,allocatable,dimension(:) :: mask
        
        if (allocated(areadata)) deallocate(areadata)
        allocate(areadata(6))
        
        do i=1,6
            xsi=getsiteindex(xsite(i))
            ysi=getsiteindex(ysite(i))
            areadata(i)%xsiteabr=siteabr(xsi)
            areadata(i)%ysiteabr=siteabr(ysi)
            areadata(i)%xsitename=trim(sitename(xsi))
            areadata(i)%ysitename=trim(sitename(ysi))
            areadata(i)%datafile=trim(plotpath) // "gongflrareacmp_" // ysite(i) // "_vs_" // xsite(i) // ".txt"
            
            mask=area(xsi,:)>0.d0 .and. area(ysi,:)>0.d0
            areadata(i)%n=count(mask)
            areadata(i)%x=pack(area(xsi,:),mask)
            areadata(i)%y=pack(area(ysi,:),mask)
            
            print *,trim(areadata(i)%datafile)
            open(newunit=unit,file=areadata(i)%datafile,action='write')
            do j=1,areadata(i)%n
                write(unit,'(F8.2,TR1,F8.2)') areadata(i)%x(j),areadata(i)%y(j)
            end do
            close(unit)
            if (allocated(mask)) deallocate(mask)
        end do
    end subroutine
    
    subroutine plot_gong_areas_linfit()
        double precision,dimension(6,16) :: lr
        integer :: i,j
        integer :: latexunit,textunit,unit
        character(len=:),allocatable :: latextablefile,texttablefile
        character(len=1024) :: plotfile,pngfile,pdffile
        character(len=100) :: label
        character(len=10) :: mstr,bstr
        
        latextablefile=trim(plotpath) // 'gongflareareacomplin_latextable.txt'
        texttablefile=trim(plotpath) // 'gongflareareacomplin_texttable.txt'
        
        open(newunit=latexunit,file=latextablefile,action='write')
        open(newunit=textunit,file=texttablefile,action='write')
        
        write(latexunit,'("\begin{table}")')
        write(latexunit,'("\tiny")')
        write(latexunit,'("\setlength{\tabcolsep}{4pt} % Reduces horizontal padding (default is 6pt)")')
        write(latexunit,'("\caption{GONG H\textalpha\ site flare area comparison regression statistics for ")',advance="no")
        write(latexunit,'("2010 to 2025. The fit is created for $y=mx+b$ where y and x are the flare areas ")',advance="no")
        write(latexunit,'("being compared (linear fit). $n$ is the number of points in the comparison, ")',advance="no")
        write(latexunit,'("$m$ is the gradient, $S_m$ is the standard error in the gradient, ")',advance="no")
        write(latexunit,'("$t_m$ and $p_m$ are the t-score and p-value for the gradient being equal to one, ")',advance="no")
        write(latexunit,'("$b$ is the intercept, $S_b$ is the standard error in the intercept, ")',advance="no")
        write(latexunit,'("$t_b$ and $p_b$ are the t-score and p-value for the intercept being equal to one, ")',advance="no")
        write(latexunit,'("$S_e$ is the standard error and $r$ is the correlation coefficient. ")',advance="no")
        write(latexunit,'("Note that for the t-scores there are $n-2$ degrees of freedom.}")')
        write(latexunit,'("\label{tab:gongsitearealinfit}")')
        write(latexunit,'("\begin{tabular}{c | r | r r r r | r r r r | r r}")')
        write(latexunit,'("\hline")')
        write(latexunit,'("Sites & $n$ & $m$ & $S_m$ & $t_m$ & $p_m$ & $b$ & $S_b$ & $t_b$ & $p_b$ & $S_e$ & $r$ \\")')  
        write(latexunit,'("\hline")')
        
        write(textunit,'("#sites_compared n m Sm tm pm b Sb rb pb Se r")')
        do i=1,6
            lr(i,:)=linreg(areadata(i)%x,areadata(i)%y)
            
            write(latexunit,'(A," vs ",A,A,I0,2(A,F5.3),A,F7.2,A,A,A,F8.3,A,F7.3,A,F7.2,A,A,A,F5.1,A,F5.3,A)') &
                            areadata(i)%ysiteabr, &
                            areadata(i)%xsiteabr," & ", &
                            nint(lr(i,1)), &
                            (" & ",lr(i,j),j=3,4)," & ", &
                            lr(i,6)," & ", &
                            pstring(lr(i,7)), &
                            (" & ",lr(i,j),j=8,9)," & ", &
                            lr(i,11)," & ", &
                            pstring(lr(i,12)), &
                            (" & ",lr(i,j),j=13,14), " \\"
            write(textunit,'(A,"_vs_",A,TR1,I4,2(TR1,F5.3),TR1,F7.2,TR1,F6.4,TR1,F8.3,TR1,F7.3,TR1,F7.2,TR1,F6.4,TR1,F7.3,TR1,F5.3)') &
                            areadata(i)%ysiteabr, &
                            areadata(i)%xsiteabr, &
                            nint(lr(i,1)), &
                            (lr(i,j),j=3,4), &
                            lr(i,6), &
                            lr(i,7), &
                            (lr(i,j),j=8,9), &
                            lr(i,11), &
                            lr(i,12), &
                            (lr(i,j),j=13,14)
        end do
        write(latexunit,'("\hline")')
        write(latexunit,'("\end{tabular}")')
        write(latexunit,'("\end{table}")')
        close(latexunit)
        close(textunit)
        
        plotfile=trim(plotpath) // "gongflrareacmplin.plt"
        pngfile=trim(plotpath) // "gongflrareacmplin.png"
        pdffile=trim(plotpath) // "gongflrareacmplin.pdf"
        
        open(newunit=unit,file=plotfile,action='write')
        do i=1,2
            write(unit,'("reset")')
            if (i==1) then
                write(unit,'("set term pngcairo size 1000,1200 enhanced")')
                write(unit,'(3A)') "set output '",trim(pngfile),"'"
            else
                write(unit,'("set term pdfcairo size 7.5,9 enhanced")')
                write(unit,'(3A)') "set output '",trim(pdffile),"'"
                write(unit,'("set pointsize 0.5")')
            end if
            
            write(unit,'(3A)') &
                "set multiplot layout 3,2 title 'GONG H_α flare area site comparisons for 2010 to 2025 with linear fit"
            write(unit,'("set logscale x")')
            write(unit,'("set logscale y")')
            write(unit,'("set yrange [10:10000]")')
            write(unit,'("set xrange [10:10000]")')
            
            do j=1,6
                write(unit,'(5A)') "set title '",areadata(j)%xsitename," vs ",areadata(j)%ysitename,"'"
                write(unit,'(3A)') "set xlabel '",areadata(j)%xsitename," Area (µh)'"
                write(unit,'(3A)') "set ylabel '",areadata(j)%ysitename," Area (µh)'"
                write(mstr,'(F5.3)') lr(j,3)
                write(bstr,'(SP,F8.3)') lr(j,8)
                bstr=adjustl(bstr)
                write(unit,'(4A)') "y(x)=",trim(mstr),"*x",trim(bstr)
                write(label,'(4A)') "y(x)=",trim(mstr),"x",trim(bstr)
                write(unit,'(5A)') "plot '",trim(areadata(j)%datafile), &
                    "' using 1:2 with points notitle lc rgb 'red',y(x) with lines title '",trim(label),"' lc rgb 'black'"
            end do
            write(unit,'("unset multiplot")')
        end do
        close(unit)
        call execute_command_line("gnuplot " // trim(plotfile))
    end subroutine

    subroutine plot_gong_areas_powerfit()
        double precision,dimension(6,16) :: lr
        integer :: i,j
        integer :: latexunit,textunit,unit
        character(len=:),allocatable :: latextablefile,texttablefile
        character(len=1024) :: plotfile,pngfile,pdffile
        character(len=100) :: label
        character(len=10) :: astr,cstr
        latextablefile=trim(plotpath) // 'gongflareareacomppower_latextable.txt'
        texttablefile=trim(plotpath) // 'gongflareareacomppower_texttable.txt'
        
        open(newunit=latexunit,file=latextablefile,action='write')
        open(newunit=textunit,file=texttablefile,action='write')
        
        write(latexunit,'("\begin{table}")')
        write(latexunit,'("\tiny")')
        write(latexunit,'("\setlength{\tabcolsep}{4pt} % Reduces horizontal padding (default is 6pt)")')
        write(latexunit,'("\caption{GONG H\textalpha\ site flare area comparison regression statistics for ")',advance="no")
        write(latexunit,'("2010 to 2025. The fit is created for $y=ax^c$ where $y$ and $x$ are ")',advance="no")
        write(latexunit,'("the flare areas being compared (power law fit). $n$ is the number of points in the ")',advance="no")
        write(latexunit,'("comparison, $m=c$ is the gradient, $S_m$ is the standard error in the gradient, ")',advance="no")
        write(latexunit,'("$t_m$ and $p_m$ are the t-score and p-value for the gradient being equal to one, ")',advance="no")
        write(latexunit,'("$b=ln(a)$ is the intercept, $S_b$ is the standard error in the intercept, ")',advance="no")
        write(latexunit,'("$t_b$ and $p_b$ are the t-score and p-value for the intercept being equal to one, ")',advance="no")
        write(latexunit,'("$S_e$ is the standard error and $r$ is the correlation coefficient. ")',advance="no")
        write(latexunit,'("Note that for the t-scores there are $n-2$ degrees of freedom.}")')
        write(latexunit,'("\label{tab:gongsitearealogfit}")')
        write(latexunit,'("\begin{tabular}{c | r | r r r r | r r r r | r r}")')
        write(latexunit,'("\hline")')
        write(latexunit,'("Sites & $n$ & $m$ & $S_m$ & $t_m$ & $p_m$ & $b$ & $S_b$ & $t_b$ & $p_b$ & $S_e$ & $r$ \\")')  
        write(latexunit,'("\hline")')
        
        write(textunit,'("#sites_compared n m Sm tm pm b Sb rb pb Se r")')
        do i=1,6
            lr(i,:)=linreg(log(areadata(i)%x),log(areadata(i)%y))
            write(latexunit,'(A," vs ",A,A,I0,2(A,F5.3),A,F7.2,A,A,A,F8.3,A,F7.3,A,F7.2,A,A,A,F5.1,A,F5.3,A)') &
                        areadata(i)%ysiteabr, &
                        areadata(i)%xsiteabr," & ", &
                        nint(lr(i,1)), &
                        (" & ",lr(i,j),j=3,4)," & ", &
                        lr(i,6)," & ", &
                        pstring(lr(i,7)), &
                        (" &",lr(i,j),j=8,9)," & ", &
                        lr(i,11)," & ", & 
                        pstring(lr(i,12)), &
                        (" & ",lr(i,j),j=13,14), " \\"
            write(textunit,'(A,"_vs_",A,TR1,I4,2(TR1,F5.3),TR1,F7.2,TR1,F6.4,TR1,F8.3,TR1,F7.3,TR1,F7.2,TR1,F6.4,TR1,F7.3,TR1,F5.3)') &
                        areadata(i)%ysiteabr, &
                        areadata(i)%xsiteabr, &
                        nint(lr(i,1)), &
                        (lr(i,j),j=3,4), &
                        lr(i,6), &
                        lr(i,7), &
                        (lr(i,j),j=8,9), &
                        lr(i,11), &
                        lr(i,12), &
                        (lr(i,j),j=13,14)
        end do
        
        write(latexunit,'("\end{tabular}")')
        write(latexunit,'("\end{table}")')
        close(latexunit)
        close(textunit)
        
        plotfile=trim(plotpath) // "gongflrareacmppower.plt"
        pngfile=trim(plotpath) // "gongflrareacmppower.png"
        pdffile=trim(plotpath) // "gongflrareacmppower.pdf"
        
        open(newunit=unit,file=plotfile,action='write')
        do i=1,2
            write(unit,'("reset")')
            if (i==1) then
                write(unit,'("set term pngcairo size 1000,1200 enhanced")')
                write(unit,'(3A)') "set output '",trim(pngfile),"'"
            else
                write(unit,'("set term pdfcairo size 7.5,9 enhanced")')
                write(unit,'(3A)') "set output '",trim(pdffile),"'"
                write(unit,'("set pointsize 0.5")')
            end if
            
            write(unit,'(3A)') &
                "set multiplot layout 3,2 title 'GONG H_α flare area site comparisons for 2010 to 2025 with power law fit"
            write(unit,'("set logscale x")')
            write(unit,'("set logscale y")')
            write(unit,'("set yrange [10:10000]")')
            write(unit,'("set xrange [10:10000]")')
            
            do j=1,6
                write(unit,'(5A)') "set title '",areadata(j)%xsitename," vs ",areadata(j)%ysitename,"'"
                write(unit,'(3A)') "set xlabel '",areadata(j)%xsitename," Area (µh)'"
                write(unit,'(3A)') "set ylabel '",areadata(j)%ysitename," Area (µh)'"
                write(astr,'(F10.2)') exp(lr(j,8))
                write(cstr,'(F8.3)') lr(j,3)
                astr=adjustl(astr)
                cstr=adjustl(cstr)
                write(unit,'(4A)') "y(x)=",trim(astr),"*x**",trim(cstr)
                write(label,'(5A)') "y(x)=",trim(astr),"x^{",trim(cstr),"}"
                write(unit,'(5A)') "plot '",trim(areadata(j)%datafile), &
                    "' using 1:2 with points notitle lc rgb 'red',y(x) with lines title '",trim(label),"' lc rgb 'black'"
            end do
            write(unit,'("unset multiplot")')
        end do
        close(unit)
        call execute_command_line("gnuplot " // trim(plotfile))
    end subroutine

    subroutine load_gong_intensities()
        integer :: i,j,unit,es
        character(len=100) :: line
        
        if (allocated(intensity)) deallocate(intensity)
        nintensity=0
        
        open(newunit=unit,file=intensityfile,action='read')
        read(unit,'(A)',iostat=es) line
        do
            read(unit,'(A)',iostat=es) line
            if (es/=0) exit
            nintensity=nintensity+1
        end do
        
        rewind(unit)
        
        allocate(intensity(6,nintensity),source=0)
        read(unit,'(A)',iostat=es) line
        do i=1,nintensity
            read(unit,'(I2,5(TR1,I2))') (intensity(j,i),j=1,6)
        end do
        close(unit)
    end subroutine

    subroutine create_gong_intensity_data()
        integer :: xsi,ysi
        integer :: i,j,unit
        logical,allocatable,dimension(:) :: mask
        
        if (allocated(intensitydata)) deallocate(intensitydata)
        allocate(intensitydata(6))
        
        do i=1,6
            xsi=getsiteindex(xsite(i))
            ysi=getsiteindex(ysite(i))
            intensitydata(i)%xsiteabr=siteabr(xsi)
            intensitydata(i)%ysiteabr=siteabr(ysi)
            intensitydata(i)%xsitename=trim(sitename(xsi))
            intensitydata(i)%ysitename=trim(sitename(ysi))
            intensitydata(i)%datafile=trim(plotpath) // "gongflrintensitycmp_" // ysite(i) // "_vs_" // xsite(i) // ".txt"
            
            mask=intensity(xsi,:)>0 .and. intensity(ysi,:)>0
            intensitydata(i)%n=count(mask)
            intensitydata(i)%x=pack(dble(intensity(xsi,:)),mask)
            intensitydata(i)%y=pack(dble(intensity(ysi,:)),mask)
            
            open(newunit=unit,file=intensitydata(i)%datafile,action='write')
            do j=1,intensitydata(i)%n
                write(unit,'(F8.2,TR1,F8.2)') intensitydata(i)%x(j),intensitydata(i)%y(j)
            end do
            close(unit)
            if (allocated(mask)) deallocate(mask)
        end do
    end subroutine
    
    subroutine plot_gong_intensities_linfit()
        double precision,dimension(6,16) :: lr
        integer :: i,j
        integer :: latexunit,textunit,unit
        character(len=:),allocatable :: latextablefile,texttablefile
        character(len=1024) :: plotfile,pngfile,pdffile
        character(len=100) :: label
        character(len=10) :: mstr,bstr
        latextablefile=trim(plotpath) // 'gongflareintensitycomplin_latextable.txt'
        texttablefile=trim(plotpath) // 'gongflareintensitycomplin_texttable.txt'
        
        open(newunit=latexunit,file=latextablefile,action='write')
        open(newunit=textunit,file=texttablefile,action='write')
        
        write(latexunit,'("\begin{table}")')
        write(latexunit,'("\tiny")')
        write(latexunit,'("\setlength{\tabcolsep}{4pt} % Reduces horizontal padding (default is 6pt)")')
        write(latexunit,'("\caption{GONG H\textalpha\ site flare intensity comparison regression statistics for ")',advance="no")
        write(latexunit,'("2010 to 2025. The fit is created for $y=mx+b$ where y and x are the flare intensities ")',advance="no")
        write(latexunit,'("being compared (linear fit). $n$ is the number of points in the comparison, ")',advance="no")
        write(latexunit,'("$m$ is the gradient, $S_m$ is the standard error in the gradient, ")',advance="no")
        write(latexunit,'("$t_m$ and $p_m$ are the t-score and p-value for the gradient being equal to one, ")',advance="no")
        write(latexunit,'("$b$ is the intercept, $S_b$ is the standard error in the intercept, ")',advance="no")
        write(latexunit,'("$t_b$ and $p_b$ are the t-score and p-value for the intercept being equal to one, ")',advance="no")
        write(latexunit,'("$S_e$ is the standard error and $r$ is the correlation coefficient.")',advance="no")
        write(latexunit,'("Note that for the t-scores there are $n-2$ degrees of freedom.}")')
        write(latexunit,'("\label{tab:gongsiteintensitylinfit}")')
        write(latexunit,'("\begin{tabular}{c | r | r r r r | r r r r | r r}")')
        write(latexunit,'("\hline")')
        write(latexunit,'("Sites & $n$ & $m$ & $S_m$ & $t_m$ & $p_m$ & $b$ & $S_b$ & $t_b$ & $p_b$ & $S_e$ & $r$ \\")')  
        write(latexunit,'("\hline")')
        
        write(textunit,'("#sites_compared n m Sm tm pm b Sb rb pb Se r")')
        do i=1,6
            lr(i,:)=linreg(intensitydata(i)%x,intensitydata(i)%y)
            write(latexunit,'(A," vs ",A,A,I0,2(A,F5.3),A,F7.2,A,A,A,F8.3,A,F7.3,A,F7.2,A,A,A,F5.1,A,F5.3,A)') &
                intensitydata(i)%ysiteabr,intensitydata(i)%xsiteabr," & ",nint(lr(i,1)),(" & ",lr(i,j),j=3,4)," & ",lr(i,6)," & ", &
                pstring(lr(i,7)),(" &",lr(i,j),j=8,9)," & ",lr(i,11)," & ", pstring(lr(i,12)),(" & ",lr(i,j),j=13,14), " \\"
            write(textunit,'(A,"_vs_",A,TR1,I4,2(TR1,F5.3),TR1,F7.2,TR1,F6.4,TR1,F8.3,TR1,F7.3,TR1,F7.2,TR1,F6.4,TR1,F7.3,TR1,F5.3)') &
                            areadata(i)%ysiteabr, &
                            areadata(i)%xsiteabr, &
                            nint(lr(i,1)), &
                            (lr(i,j),j=3,4), &
                            lr(i,6), &
                            lr(i,7), &
                            (lr(i,j),j=8,9), &
                            lr(i,11), &
                            lr(i,12), &
                            (lr(i,j),j=13,14)
        end do
        
        write(latexunit,'("\end{tabular}")')
        write(latexunit,'("\end{table}")')
        close(latexunit)
        close(textunit)
        
        plotfile=trim(plotpath) // "gongflrintensitycmplin.plt"
        pngfile=trim(plotpath) // "gongflrintensitycmplin.png"
        pdffile=trim(plotpath) // "gongflrintensitycmplin.pdf"
        
        open(newunit=unit,file=plotfile,action='write')
        do i=1,2
            write(unit,'("reset")')
            if (i==1) then
                write(unit,'("set term pngcairo size 1000,1200 enhanced")')
                write(unit,'(3A)') "set output '",trim(pngfile),"'"
            else
                write(unit,'("set term pdfcairo size 7.5,9 enhanced")')
                write(unit,'(3A)') "set output '",trim(pdffile),"'"
                write(unit,'("set pointsize 0.5")')
            end if
            
            write(unit,'(3A)') &
                "set multiplot layout 3,2 title 'GONG H_α flare intensity site comparisons for 2010 to 2025 with linear fit"
            !write(unit,'("set logscale x")')
            !write(unit,'("set logscale y")')
            write(unit,'("set yrange [15:63]")')
            write(unit,'("set xrange [15:63]")')
            
            do j=1,6
                write(unit,'(5A)') "set title '",intensitydata(j)%xsitename," vs ",intensitydata(j)%ysitename,"'"
                write(unit,'(3A)') "set xlabel '",intensitydata(j)%xsitename," Intensity'"
                write(unit,'(3A)') "set ylabel '",intensitydata(j)%ysitename," Intensity'"
                write(mstr,'(F5.3)') lr(j,3)
                write(bstr,'(SP,F8.3)') lr(j,8)
                bstr=adjustl(bstr)
                write(unit,'(4A)') "y(x)=",trim(mstr),"*x",trim(bstr)
                write(label,'(4A)') "y(x)=",trim(mstr),"x",trim(bstr)
                write(unit,'(5A)') "plot '",trim(intensitydata(j)%datafile), &
                    "' using 1:2 with points notitle lc rgb 'red',y(x) with lines title '",trim(label),"' lc rgb 'black'"
            end do
            write(unit,'("unset multiplot")')
        end do
        close(unit)
        call execute_command_line("gnuplot " // trim(plotfile))
    end subroutine

end program
