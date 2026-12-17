module fits
    implicit none

    interface getkeyvalue
        module procedure :: getkeyvalue_str
        module procedure :: getkeyvalue_int
        module procedure :: getkeyvalue_dble
    end interface
    
    private :: extractkeyvalue
    private :: getkeyvalue_str
    private :: getkeyvalue_int
    private :: getkeyvalue_dble
    
contains
    subroutine extractkeyvalue(line,key,value)
        character(len=*),intent(in) :: line
        character(len=*),intent(out) :: key
        character(len=*),intent(out) :: value
        integer :: p,i
        
        key=line(1:8)
        if (trim(key)=='END') then
            value=''
        elseif (trim(key)=='COMMENT') then
            value=adjustl(line(9:80))
        else
            p=index(line,"=")
            key=line(1:p-1)
            value=adjustl(line(p+1:80))
            if (value(1:1)=="'") then
                do i=2,len(value)
                    if (value(i:i)=="'") then
                        value=value(2:i-1)
                        exit
                    end if
                end do
            end if
        end if
    end subroutine
    
    subroutine readfitsfile(infile,nkeys,hdrkey,hdrvalue,arr)
        character(len=*),intent(in) :: infile
        integer,intent(out) :: nkeys
        character(len=*),intent(out),allocatable,dimension(:) :: hdrkey
        character(len=*),intent(out),allocatable,dimension(:) :: hdrvalue
        integer,intent(out),allocatable,dimension(:,:) :: arr
        
        logical :: exist
        character(len=2880) :: block
        character(len=80) :: line
        integer :: unit
        integer :: i
        character(len=8) :: key
        character(len=71) :: value
        integer :: es
        integer :: nx,ny,bpp
        integer(kind=1),allocatable,dimension(:,:) :: arr1
        integer(kind=2),allocatable,dimension(:,:) :: arr2
        
        nkeys=0
        if (allocated(hdrkey)) deallocate(hdrkey)
        if (allocated(hdrvalue)) deallocate(hdrvalue)
        if (allocated(arr)) deallocate(arr)
        
        inquire(file=infile,exist=exist)
        if (.not.exist) return
        
        open(newunit=unit,file=infile,action='read',access='stream',convert='big_endian')
        do while(.true.)
            read(unit=unit,iostat=es) block
            do i=1,2880,80
                line=block(i:i+79)
                call extractkeyvalue(line,key,value)
                if (trim(key)=='NAXIS1') read(value,*) nx
                if (trim(key)=='NAXIS2') read(value,*) ny
                if (trim(key)=='BITPIX') read(value,*) bpp
                if (nkeys==0) then
                    allocate(hdrkey(1))
                    allocate(hdrvalue(1))
                    hdrkey(1)=key
                    hdrvalue(1)=value
                    nkeys=1
                else
                    hdrkey=[hdrkey,key]
                    hdrvalue=[hdrvalue,value]
                    nkeys=nkeys+1
                end if
                if (trim(key)=='END') exit
            end do
            if (trim(key)=='END') exit
        end do
        
        if (es==0) then
            if (bpp==8) then
                allocate(arr1(nx,ny),stat=es)
                if (es==0) read(unit=unit,iostat=es) arr1
            elseif (bpp==16) then
                allocate(arr2(nx,ny),stat=es)
                if (es==0) read(unit=unit,iostat=es) arr2
            end if
        end if
        close(unit)
        
        if (es==0) then
            allocate(arr(nx,ny))
            if (bpp==8) then
                arr=int(arr1)
            elseif (bpp==16) then
                arr=int(arr2)
            end if
        end if
        
        if (allocated(arr1)) deallocate(arr1)
        if (allocated(arr2)) deallocate(arr2)
    end subroutine

    subroutine getkeyvalue_str(hdrkey,hdrvalue,keyname,value,success)
        character(len=*),intent(in),dimension(:) :: hdrkey
        character(len=*),intent(in),dimension(:) :: hdrvalue
        character(len=*),intent(in) :: keyname
        character(len=:),intent(out),allocatable :: value
        logical,intent(out) :: success
        
        integer :: nkeys
        integer :: i
        
        success=.false.
        nkeys=size(hdrkey)
        if (nkeys/=size(hdrvalue)) return
        
        do i=1,nkeys
            if (trim(hdrkey(i))==trim(keyname)) then
                value=trim(hdrvalue(i))
                success=.true.
                exit
            end if
        end do
    end subroutine
    
    subroutine getkeyvalue_int(hdrkey,hdrvalue,keyname,value,success)
        character(len=*),intent(in),dimension(:) :: hdrkey
        character(len=*),intent(in),dimension(:) :: hdrvalue
        character(len=*),intent(in) :: keyname
        integer,intent(out) :: value
        logical,intent(out) :: success
        
        integer :: nkeys
        integer :: i
        integer :: es
        
        success=.false.
        nkeys=size(hdrkey)
        if (nkeys/=size(hdrvalue)) return
        
        do i=1,nkeys
            if (trim(hdrkey(i))==trim(keyname)) then
                read(hdrvalue(i),fmt=*,iostat=es) value
                if (es==0) success=.true.
                exit
            end if
        end do
    end subroutine
    
    subroutine getkeyvalue_dble(hdrkey,hdrvalue,keyname,value,success)
        character(len=*),intent(in),dimension(:) :: hdrkey
        character(len=*),intent(in),dimension(:) :: hdrvalue
        character(len=*),intent(in) :: keyname
        double precision,intent(out) :: value
        logical,intent(out) :: success
        
        integer :: nkeys
        integer :: i
        integer :: es
        
        success=.false.
        nkeys=size(hdrkey)
        if (nkeys/=size(hdrvalue)) return
        
        do i=1,nkeys
            if (trim(hdrkey(i))==trim(keyname)) then
                read(hdrvalue(i),fmt=*,iostat=es) value
                if (es==0) success=.true.
                exit
            end if
        end do
    end subroutine

end module
        
