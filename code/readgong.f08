module readgong
    use fits
    use timefuncs
    use anglefuncs
    use quickselectfuncs
    implicit none
    
    type gong
        character :: imgtype
        integer :: xsize
        integer :: ysize
        type(time) :: dateobs
        character(len=:),allocatable :: sitename
        character(len=:),allocatable :: siteabr
        double precision :: im_xc
        double precision :: im_yc
        double precision :: im_r
        double precision :: im_dr
        double precision :: solar_b0
        double precision :: solar_r
        double precision,allocatable,dimension(:,:) :: inimg
        double precision,allocatable,dimension(:,:) :: lcimg
        integer :: lc_n
        double precision,allocatable,dimension(:) :: lc_rv
        double precision,allocatable,dimension(:) :: lc_pix
        double precision,allocatable,dimension(:,:) :: rvpix
        double precision,allocatable,dimension(:,:) :: latpix
        double precision,allocatable,dimension(:,:) :: lonpix
        double precision,allocatable,dimension(:,:) :: areapix
        double precision,allocatable,dimension(:,:) :: dareapix
        
    contains
        procedure :: compute_bangle
        procedure :: getpixparam
        procedure :: gethalpha
        procedure :: getintensity
        procedure :: getmagnetogram
        procedure :: cleanup=>gong_cleanup
        procedure :: limbcorrection
        procedure :: showimg=>gong_showimg
        procedure :: showlimbcurve=>gong_showlimbcurve
    end type
    
    interface gong
        module procedure :: gong_constructor
    end interface
    
    private :: gong_constructor
    private :: getsitename
    
contains
    function getsitename(siteabr) result(r)
        character(len=*),intent(in) :: siteabr
        
        character(len=:),allocatable :: r
        
        if (trim(siteabr)=='BB') then
            r='Big Bear'
        elseif (trim(siteabr)=='CT') then
            r='Cera Tololo'
        elseif (trim(siteabr)=='LE') then
            r='Learmonth'
        elseif (trim(siteabr)=='ML') then
            r='Mauna Loa'
        elseif (trim(siteabr)=='TD') then
            r='Tiede'
        elseif (trim(siteabr)=='UD') then
            r='Udaipur'
        else
            r=''
        end if
    end function
    
    subroutine compute_bangle(this)
        class(gong),intent(inout) :: this
        
        double precision :: T
        double precision :: M
        double precision :: L0
        double precision :: C
        double precision :: L
        
        T=(this%dateobs%jd-2451545.d0)/36525.d0
        M=radians(357.5291d0+35999.0503d0*T+0.0001559d0*T**2+0.00000048d0*T**3)
        L0=280.4665d0+36000.7698d0*T+0.0003032d0*T**2
        C=(1.9146d0-0.004847d0*T-0.0000101d0*T**2)*sin(M)+(0.01999d0-0.000101d0*T)*sin(2.d0*M)+0.00029*sin(3.d0*M)
        L=mod(L0+C,360.d0)
        this%solar_b0=asin(sin(radians(7.25d0))*sin(radians(L-73.67d0)))
    end subroutine
    
    subroutine getpixparam(this)
        class(gong),intent(inout) :: this
        
        integer :: i,j
        double precision :: x,y
        double precision :: rp
        double precision :: drv
        double precision :: rho1
        double precision :: drho1
        double precision :: rho
        double precision :: drho
        double precision :: theta
        
        allocate(this%rvpix(this%xsize,this%ysize),source=0.d0)
        allocate(this%latpix(this%xsize,this%ysize),source=-999.d0)
        allocate(this%lonpix(this%xsize,this%ysize),source=-999.d0)
        allocate(this%areapix(this%xsize,this%ysize),source=0.d0)
        allocate(this%dareapix(this%xsize,this%ysize),source=0.d0)
        
        do i=1,this%xsize
            do j=1,this%ysize
                x=-(dble(i)-this%im_xc)
                y=dble(j)-this%im_yc
                rp=sqrt(x**2+y**2)
                this%rvpix(i,j)=rp/this%im_r
                if (this%rvpix(i,j)<1.d0) then
                    rho1=this%solar_r*this%rvpix(i,j)
                    rho=asin(rho1/this%solar_r)-rho1
                    theta=atan2(x,y)
                    this%latpix(i,j)=asin(sin(this%solar_b0)*cos(rho)+cos(this%solar_b0)*sin(rho)*cos(-theta))
                    this%lonpix(i,j)=asin(sin(rho)*sin(-theta)/cos(this%latpix(i,j)))
                    this%areapix(i,j)=1.d6/(2.d0*pi*(this%im_r**2)*cos(rho))
                    drv=sqrt((1.d0/this%im_r)**2+(-rp*this%im_dr/(this%im_r**2))**2)
                    drho1=abs(this%solar_r*drv)
                    drho=abs(((1.d0/(this%solar_r*sqrt(1-(rho1/this%solar_r)**2)))-1.d0)*drho1)
                    this%dareapix(i,j)=(1.d6/(2.d0*pi*this%im_r**2))*sqrt((-2.d0*this%im_dr/this%im_r)**2+(tan(rho)*drho)**2)
                end if
            end do
        end do
    end subroutine
    
    subroutine limbcorrection(this)
        class(gong),intent(inout) :: this
        integer :: i,j,k
        double precision,allocatable,dimension(:,:) :: arr
        integer :: maxn
        integer ,allocatable,dimension(:) :: n
        double precision :: m
        double precision :: f
        
        allocate(this%lcimg(this%xsize,this%ysize))
        
        this%lc_rv=([0.d0,(0.01d0*dble(i),i=20,100)])
        this%lc_n=size(this%lc_rv)
        allocate(this%lc_pix(this%lc_n))
        allocate(n(this%lc_n),source=0)
        maxn=int(((0.2d0*pi*this%im_r)**2)*1.1)
        allocate(arr(this%lc_n,maxn))
        
        do i=1,this%xsize
            do j=1,this%ysize
                if (this%rvpix(i,j)<1.0d0) then
                    if (this%rvpix(i,j)<0.2d0) then
                        n(1)=n(1)+1
                        arr(1,n(1))=this%inimg(i,j)
                    else
                        k=nint((this%rvpix(i,j)-0.2d0)*100.d0+2.d0)
                        n(k)=n(k)+1
                        arr(k,n(k))=this%inimg(i,j)
                    end if
                end if
            end do
        end do
        
        do i=1,this%lc_n
            this%lc_pix(i)=quickselect(n(i)/2,arr(i,1:n(i)))
        end do
        
        do i=1,this%xsize
            do j=1,this%ysize
                if (this%rvpix(i,j)<0.2d0) then
                    this%lcimg(i,j)=this%inimg(i,j)/this%lc_pix(1)
                elseif (this%rvpix(i,j)>=1.d0) then
                    this%lcimg(i,j)=0.d0
                else
                    k=int((this%rvpix(i,j)-0.2d0)*100.d0+2.d0)
                    m=(this%lc_pix(k+1)-this%lc_pix(k))/(this%lc_rv(k+1)-this%lc_rv(k))
                    f=m*(this%rvpix(i,j)-this%lc_rv(k))+this%lc_pix(k)
                    this%lcimg(i,j)=this%inimg(i,j)/f
                end if
            end do
        end do
        
        if (allocated(arr)) deallocate(arr)
        if (allocated(n)) deallocate(n)
    end subroutine
    
    function verify_ha_image(hdrkey,hdrvalue,arr) result(success)
        character(len=*),intent(in),allocatable,dimension(:) :: hdrkey
        character(len=*),intent(in),allocatable,dimension(:) :: hdrvalue
        integer,intent(in),allocatable,dimension(:,:) :: arr
        logical :: success
        logical :: s2
        integer :: xsize,ysize
        double precision :: v
        double precision :: r
        integer :: thresh
        
        call getkeyvalue(hdrkey,hdrvalue,'BC-SETPT',v,s2)
        if (.not.s2) then
            success=.true.
            return
        end if
        
        thresh=int(v/3)
        
        call getkeyvalue(hdrkey,hdrvalue,'NAXIS1',xsize,success)
        if (.not.success) return
        call getkeyvalue(hdrkey,hdrvalue,'NAXIS2',ysize,success)
        if (.not.success) return
        
        r=(900.d0/1024.d0)*dble(xsize/2)
        success=dble(count(arr<thresh))/dble((xsize*ysize))<0.5d0
    end function
    
    subroutine gethalpha(this,hdrkey,hdrvalue,arr,success)
        class(gong),intent(inout) :: this
        character(len=*),intent(in),allocatable,dimension(:) :: hdrkey
        character(len=*),intent(in),allocatable,dimension(:) :: hdrvalue
        integer,intent(in),allocatable,dimension(:,:) :: arr
        logical,intent(out) :: success
        
        character(len=:),allocatable :: vs
        integer,dimension(7) :: tv
        integer :: i,j,k
        logical :: s2
        double precision,allocatable,dimension(:) :: cpix
        double precision :: bcsetpt
        double precision :: sumx,sumy,npix
        double precision ::  minr,maxr
        integer :: skybrite
        double precision :: sharpnss
        double precision :: bcscale
        integer,allocatable,dimension(:,:) :: cimg
        double precision,allocatable,dimension(:,:) :: blr
        double precision :: mean
        
        success=verify_ha_image(hdrkey,hdrvalue,arr)
        if (success) then
            tv=0
            call getkeyvalue(hdrkey,hdrvalue,'DATE-OBS',vs,success)
            if (success) then
                read(vs,fmt='(I4,5(TR1,I2))') (tv(i),i=1,6)
                this%dateobs=time(values=tv)
            end if
        end if
        if (success) call getkeyvalue(hdrkey,hdrvalue,'SOLAR-B0',this%solar_b0,success)
        if (success) this%solar_b0=radians(this%solar_b0)
        if (success) call getkeyvalue(hdrkey,hdrvalue,'SOLAR-R',this%solar_r,success)
        if (success) this%solar_r=radians(this%solar_r/3600.d0)
        if (success) then
            call getkeyvalue(hdrkey,hdrvalue,'BC-SCALE',bcscale,s2)
            if (s2) then
                success=abs(bcscale-1.d0)<0.1
            end if
        end if
        
        if (success) then
            call getkeyvalue(hdrkey,hdrvalue,'SKYBRITE',skybrite,s2)
            if (.not.s2) skybrite=(sum(arr(1:320,1:320))+sum(arr(1:320,this%ysize-319:this%ysize))+ &
                sum(arr(this%xsize-319:this%xsize,this%ysize-319:this%ysize))+sum(arr(this%xsize-319:this%xsize,1:320)))/409600
            call getkeyvalue(hdrkey,hdrvalue,'BC-SETPT',bcsetpt,s2)
            if (.not.s2) then
                cpix=pack(arr((this%xsize/2)-64:(this%xsize/2)+63,(this%ysize/2)-64:(this%ysize/2)+63),mask=.true.)
                bcsetpt=dble(quickselect(size(cpix/2),cpix))
                deallocate(cpix)
            end if
            call getkeyvalue(hdrkey,hdrvalue,'SHARPNSS',sharpnss,s2)
            if (.not.s2) then
                cimg=arr((this%xsize/2)-64:(this%xsize/2)+63,(this%ysize/2)-64:(this%ysize/2)+63)
                allocate(blr(128,128),source=0.d0)
                do i=5,124
                    do j=5,124
                        blr(i,j)=dble(cimg(i,j))/(dble(sum(cimg(i-4:i+4,j-4:j+4)))/9.d0)
                    end do
                end do
                cpix=pack(blr(5:124,5:124),mask=.true.)
                mean=sum(cpix)/dble(size(cpix))
                sharpnss=sqrt(sum((cpix-mean)**2)/dble(size(cpix)-1))
                deallocate(cimg)
                deallocate(cpix)
                deallocate(blr)
            end if

            if (sharpnss>0.1d0) success=.false.
        end if
        
        
        if (success) then
            this%inimg=(dble(arr)-skybrite)/(bcsetpt-skybrite)
        
            do k=1,3
                npix=0
                sumx=0.d0
                sumy=0.d0
                select case (k)
                    case(1)
                        minr=sqrt(dble(count(this%inimg>0.35))/pi)
                    case(2)
                        do i=1,this%xsize
                            do j=1,this%ysize
                                if (this%inimg(i,j)>0.33) then
                                    npix=npix+1
                                    sumx=sumx+dble(i)
                                    sumy=sumy+dble(j)
                                end if
                            end do
                        end do
                        this%im_xc=sumx/dble(npix)
                        this%im_yc=sumy/dble(npix)
                        this%im_r=sqrt(dble(npix)/pi)
                    case(3)
                        maxr=sqrt(dble(count(this%inimg>0.31))/pi)
                end select
            end do
            success=abs(this%im_xc-dble(this%xsize)/2.d0)<0.05d0*dble(this%xsize)/2.d0 .and. &
                abs(this%im_yc-dble(this%ysize)/2.d0)<0.05d0*dble(this%ysize)/2.d0
            if (success) then
                this%im_dr=max(abs(maxr-this%im_r),abs(minr-this%im_r))
                call this%getpixparam()
                call this%limbcorrection()
                success=this%lc_pix(this%lc_n)<this%lc_pix(1)*0.6d0
                if (success) then
                    success=dble(count(this%lcimg>1.5d0))<0.1d0*pi*this%im_r**2
                end if
            end if
        end if
        
        if (success) success=.not.any(this%lcimg<0.d0)
         
        if (.not. success) call this%cleanup()
        
        if (allocated(vs)) deallocate(vs)
        if (allocated(cpix)) deallocate(cpix)
        if (allocated(cimg)) deallocate(cimg)
        if (allocated(blr)) deallocate(blr)
            
    end subroutine
    
    subroutine getintensity(this,hdrkey,hdrvalue,arr,success)
        class(gong),intent(inout) :: this
        character(len=*),intent(in),allocatable,dimension(:) :: hdrkey
        character(len=*),intent(in),allocatable,dimension(:) :: hdrvalue
        integer,intent(in),allocatable,dimension(:,:) :: arr
        logical,intent(out) :: success
        
        character(len=:),allocatable :: vs
        integer,dimension(7) :: tv
        double precision :: bscale
        double precision :: bzero
        integer :: i
        double precision,allocatable,dimension(:) :: cpix
        
        call getkeyvalue(hdrkey,hdrvalue,'BSCALE',bscale,success)
        if (success) call getkeyvalue(hdrkey,hdrvalue,'BZERO',bzero,success)
        if (success) call getkeyvalue(hdrkey,hdrvalue,'DATE-OBS',vs,success)
        if (success) then
            read(vs,'(I4,2(TR1,I2))') (tv(i),i=1,3)
            call getkeyvalue(hdrkey,hdrvalue,'TIME-OBS',vs,success)
            if (success) read(vs,'(I2,2(TR1,I2))') (tv(i),i=4,6)
            this%dateobs=time(values=tv)
        end if
        if (success) call getkeyvalue(hdrkey,hdrvalue,'RADIUS',this%solar_r,success)
        if (success) call this%compute_bangle()
        if (success) call getkeyvalue(hdrkey,hdrvalue,'FNDLMBXC',this%im_xc,success)
        if (success) call getkeyvalue(hdrkey,hdrvalue,'FNDLMBYC',this%im_yc,success)
        if (success) call getkeyvalue(hdrkey,hdrvalue,'FNDLMBMI',this%im_r,success)
        if (success) call getkeyvalue(hdrkey,hdrvalue,'FNDLMBAN',this%im_dr,success)
        if (success) this%im_dr=this%im_dr/2.d0
        if (success) then
            this%inimg=dble(arr)*bscale+bzero
            call this%getpixparam()
            cpix=pack(this%inimg,mask=this%rvpix<1.d0)
            this%inimg=this%inimg/quickselect(size(cpix)/2,cpix)
            call this%limbcorrection()
            if (dble(count(this%lcimg>1.5d0))>0.1d0*pi*this%im_r**2) success=.false.
        end if
        
        if (allocated(vs)) deallocate(vs)
        if (allocated(cpix)) deallocate(cpix)
    end subroutine
    
    subroutine getmagnetogram(this,hdrkey,hdrvalue,arr,success)
        class(gong),intent(inout) :: this
        character(len=*),intent(in),allocatable,dimension(:) :: hdrkey
        character(len=*),intent(in),allocatable,dimension(:) :: hdrvalue
        integer,intent(in),allocatable,dimension(:,:) :: arr
        logical,intent(out) :: success
        
        character(len=:),allocatable :: vs
        integer,dimension(7) :: tv
        double precision :: bscale
        double precision :: bzero
        integer :: i
        
        call getkeyvalue(hdrkey,hdrvalue,'BSCALE',bscale,success)
        if (success) call getkeyvalue(hdrkey,hdrvalue,'BZERO',bzero,success)
        if (success) call getkeyvalue(hdrkey,hdrvalue,'DATE-OBS',vs,success)
        if (success) then
            read(vs,'(I4,2(TR1,I2))') (tv(i),i=1,3)
            call getkeyvalue(hdrkey,hdrvalue,'TIME-OBS',vs,success)
            if (success) read(vs,'(I2,2(TR1,I2))') (tv(i),i=4,6)
            this%dateobs=time(values=tv)
        end if
        if (success) call getkeyvalue(hdrkey,hdrvalue,'RADIUS',this%solar_r,success)
        if (success) call this%compute_bangle()
        if (success) call getkeyvalue(hdrkey,hdrvalue,'FNDLMBXC',this%im_xc,success)
        if (success) call getkeyvalue(hdrkey,hdrvalue,'FNDLMBYC',this%im_yc,success)
        if (success) call getkeyvalue(hdrkey,hdrvalue,'FNDLMBMI',this%im_r,success)
        if (success) call getkeyvalue(hdrkey,hdrvalue,'FNDLMBAN',this%im_dr,success)
        if (success) this%im_dr=this%im_dr/2.d0
        if (success) then
            call this%getpixparam()
            this%inimg=dble(arr)*bscale+bzero
            where(this%rvpix>=1.d0)
                this%inimg=-4000.d0
            end where
        end if
        
        if (allocated(vs)) deallocate(vs)
    end subroutine
    
    function gong_constructor(file) result(g)
        character(len=*),intent(in) :: file
        
        type(gong) :: g
        integer :: nkeys
        character(len=8),allocatable,dimension(:) :: hdrkey
        character(len=71),allocatable,dimension(:) :: hdrvalue
        integer,allocatable,dimension(:,:) :: arr
        logical :: success
        character(len=:),allocatable :: vs
        
        call g%cleanup()
        
        call readfitsfile(file,nkeys,hdrkey,hdrvalue,arr)
        if (nkeys==0 .or. .not.allocated(arr)) return
        
        call getkeyvalue(hdrkey,hdrvalue,'IMTYPE',vs,success)
        if (.not.success) call getkeyvalue(hdrkey,hdrvalue,'DTYPE',vs,success)
        
        if (success) then
            g%imgtype=vs(1:1)
            call getkeyvalue(hdrkey,hdrvalue,'NAXIS1',g%xsize,success)
            if (success) call getkeyvalue(hdrkey,hdrvalue,'NAXIS2',g%ysize,success)
            if (success) call getkeyvalue(hdrkey,hdrvalue,'SITE',g%siteabr,success)
            if (success) g%sitename=getsitename(g%siteabr)
        end if
        
        if (success) then
            if (g%imgtype=='H') then
                call g%gethalpha(hdrkey,hdrvalue,arr,success)
            elseif (g%imgtype=='I') then
                call g%getintensity(hdrkey,hdrvalue,arr,success)
            elseif (g%imgtype=='M') then
                call g%getmagnetogram(hdrkey,hdrvalue,arr,success)
            end if
        end if
        
        if (.not.success) call g%cleanup()
        
        if (allocated(hdrkey)) deallocate(hdrkey)
        if (allocated(hdrvalue)) deallocate(hdrvalue)
        if (allocated(vs)) deallocate(vs)
        if (allocated(arr)) deallocate(arr)
    end function
    
    subroutine gong_showimg(this,filename,xsize,ysize,minpix,maxpix,imtype,temppath)
        class(gong),intent(in) :: this
        character(len=*),intent(in) :: filename
        double precision :: xsize
        double precision :: ysize
        double precision :: minpix
        double precision :: maxpix
        character(len=*),intent(in) :: imtype
        character(len=*),intent(in) :: temppath
        
        logical :: exist
        character(len=:),allocatable :: filetype
        character(len=:),allocatable :: datafile
        character(len=:),allocatable :: plotfile
        integer :: unit
        integer :: i,j
        double precision,allocatable,dimension(:,:) :: d
        character(len=:),allocatable :: imlabelstr
        character(len=:),allocatable :: gonglabelstr
        
        !character(len=1000) :: label
        
        if (trim(imtype)/='inimg' .and. trim(imtype)/='lcimg') return
        
        if (filename(len_trim(filename)-2:len_trim(filename))=='pdf') then
            filetype='pdfcairo'
        elseif (filename(len_trim(filename)-2:len_trim(filename))=='png') then
            filetype='pngcairo'
        else
            return
        end if
        
        inquire(file=temppath,exist=exist)
        if (.not.exist) return
        
        if (imtype=='inimg') then
            d=this%inimg
            imlabelstr="Original Image"
        else
            imlabelstr="Limb-darkenning Corrected Image"
            d=this%lcimg
        end if
        
        select case(this%imgtype)
            case('H')
                gonglabelstr='H-Alpha'
            case('I')
                gonglabelstr='Intensity'
            case('M')
                gonglabelstr='Magnetogram'
        end select
            
        datafile=trim(temppath) // 'data.txt'
        open(newunit=unit,file=datafile,action='write')
        do j=1,this%ysize
            if (this%imgtype=='M') then
                write(unit=unit,fmt='(I0)',advance='no') nint(d(1,j))
                do i=2,this%xsize
                    write(unit=unit,fmt='(TR1,I0)',advance='no') nint(d(i,j))
                end do
                write(unit=unit,fmt=*)
            else
                write(unit=unit,fmt='(F5.3)',advance='no') d(1,j)
                do i=2,this%xsize
                    write(unit=unit,fmt='(TR1,F5.3)',advance='no') d(i,j)
                end do
                write(unit=unit,fmt=*)
            end if
        end do
        close(unit)
        
        plotfile=trim(temppath) // 'plot.txt'
        open(newunit=unit,file=plotfile,action='write')
        if (filetype=='pngcairo') then
            write(unit,'("set term ",A," size ",I0,",",I0," enhanced")')  filetype,int(xsize),int(ysize)
        else
            write(unit,'("set term ",A," size ",F5.2,",",F5.2," enhanced")')  filetype,xsize,ysize
        end if
        write(unit,'(3A)') "set output '",trim(filename),"'"
        write(unit,'("unset colorbox")')
        write(unit,'(A,I0,A)') "set xrange [1:",this%xsize,"]"
        write(unit,'(A,I0,A)') "set yrange [1:",this%ysize,"]"
        write(unit,'("set palette gray")')
        write(unit,'(2(A,F9.3),A)') "set cbrange [",minpix,":",maxpix,"]"
        write(unit,'("set size square")')
        write(unit,'("unset xtics")')
        write(unit,'("unset ytics")')
        write(unit,'("set lmargin 0")')
        write(unit,'("set rmargin 0")')
        write(unit,'("set tmargin 0")')
        write(unit,'("set bmargin 0")')
        write(unit,'(2A,3(TR1,A),A)') "set label '",this%sitename,this%dateobs%to_str('%Y-%m-%dT%H:%M:%S'),gonglabelstr, &
            imlabelstr,"' at screen 0.01, 0.01 left front textcolor rgb 'white'"
        write(unit,'(3A)') "plot '",datafile,"' matrix with image"
        close(unit)
        
        call execute_command_line("gnuplot " // trim(plotfile))
        
        open(newunit=unit,file=datafile,action='read')
        close(unit=unit,status='delete')
        open(newunit=unit,file=plotfile,action='read')
        close(unit=unit,status='delete')
        
    end subroutine
    
    subroutine gong_showlimbcurve(this,filename,xsize,ysize,temppath,showtitle)
        class(gong),intent(in) :: this
        character(len=*),intent(in) :: filename
        double precision :: xsize
        double precision :: ysize
        character(len=*),intent(in) :: temppath
        logical,intent(in) :: showtitle
        logical :: exist
        character(len=:),allocatable :: filetype
        character(len=:),allocatable :: datafile
        character(len=:),allocatable :: plotfile
        integer :: unit
        integer :: i
        character(len=:),allocatable :: imtype
        
        if (filename(len_trim(filename)-2:len_trim(filename))=='pdf') then
            filetype='pdfcairo'
        elseif (filename(len_trim(filename)-2:len_trim(filename))=='png') then
            filetype='pngcairo'
        else
            return
        end if
        
        if (this%imgtype=='M') then
            return
        elseif (this%imgtype=='I') then
            imtype='Intensity'
        else
            imtype='H-Alpha'
        end if
        
        inquire(file=temppath,exist=exist)
        if (.not.exist) return
        
        datafile=trim(temppath) // 'data.txt'
        open(newunit=unit,file=datafile,action='write')
        do i=1,this%lc_n
            write(unit,'(F5.3,TR1,F5.3)') this%lc_rv(i),this%lc_pix(i)
        end do
        close(unit)
        
        plotfile=trim(temppath) // 'plot.txt'
        open(newunit=unit,file=plotfile,action='write')
        if (filetype=='pngcairo') then
            write(unit,'("set term ",A," size ",I0,",",I0," enhanced")')  filetype,int(xsize),int(ysize)
        else
            write(unit,'("set term ",A," size ",F5.2,",",F5.2," enhanced")')  filetype,xsize,ysize
        end if
        write(unit,'(3A)') "set output '",trim(filename),"'"
        write(unit,'(A)') "set xlabel 'Solar Radii'"
        write(unit,'(A)') "set ylabel 'Pixel Intensity'"
        if (showtitle) write(unit,'(2A,2(TR1,A,TR1,A),A)') "set title '",this%sitename,this%dateobs%to_str('%Y-%m-%dT%H:%M:%S'), &
            imtype," Disk Brightness Curve"
        write(unit,'(3A)') "plot '",datafile,"' with linespoints notitle lc rgb 'red'"
        close(unit)
        
        call execute_command_line("gnuplot " // trim(plotfile))
        
        open(newunit=unit,file=datafile,action='read')
        close(unit=unit,status='delete')
        open(newunit=unit,file=plotfile,action='read')
        close(unit=unit,status='delete')
    end subroutine
    
    subroutine gong_cleanup(this)
        class(gong),intent(inout) :: this
        
        this%imgtype=''
        this%xsize=0
        this%ysize=0
        this%dateobs=time(jd=0.d0)
        if (allocated(this%sitename)) deallocate(this%sitename)
        if (allocated(this%siteabr)) deallocate(this%siteabr)
        this%im_xc=0.d0
        this%im_yc=0.d0
        this%im_r=0.d0
        this%solar_b0=0.d0
        this%solar_r=0.d0
        
        if (allocated(this%inimg)) deallocate(this%inimg)
        if (allocated(this%lcimg)) deallocate(this%lcimg)
        if (allocated(this%lc_rv)) deallocate(this%lc_rv)
        if (allocated(this%lc_pix)) deallocate(this%lc_pix)
        if (allocated(this%rvpix)) deallocate(this%rvpix)
        if (allocated(this%latpix)) deallocate(this%latpix)
        if (allocated(this%lonpix)) deallocate(this%lonpix)
        if (allocated(this%areapix)) deallocate(this%areapix)
        if (allocated(this%dareapix)) deallocate(this%dareapix)
    end subroutine

end module
