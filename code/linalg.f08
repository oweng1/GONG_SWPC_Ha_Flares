module linalg
    use stats, only: gln=>gammln, bcf=>betacf, bi=>betai
    
    implicit none
    
    interface matmultvec
        module procedure matmultvec_int,matmultvec_int8,matmultvec_real,matmultvec_dble
    end interface
    
    interface vecmultmat
        module procedure vecmultmat_int,vecmultmat_int8,vecmultmat_real,vecmultmat_dble
    end interface
    
    interface matmult
        module procedure matmult_int,matmult_int8,matmult_real,matmult_dble
    end interface
    
    interface pivoting_vec
        module procedure pivoting_vec_int,pivoting_vec_int8,pivoting_vec_real,pivoting_vec_dble
    end interface
    
    interface pivoting_mat
        module procedure pivoting_mat_int,pivoting_mat_int8,pivoting_mat_real,pivoting_mat_dble
    end interface
    
    interface inverse
        module procedure inverse_int,inverse_int8,inverse_real,inverse_dble
    end interface
    
    interface linreg
        module procedure linreg_int,linreg_int8,linreg_real,linreg_dble
    end interface
    
    interface polynom_fit
        module procedure polynom_fit_int,polynom_fit_int8,polynom_fit_real,polynom_fit_dble
    end interface
    
    interface polynom_eval
        module procedure polynom_eval_int,polynom_eval_int8,polynom_eval_real,polynom_eval_dble
    end interface
    
    private :: matmultvec_int,matmultvec_int8,matmultvec_real,matmultvec_dble
    private :: vecmultmat_int,vecmultmat_int8,vecmultmat_real,vecmultmat_dble
    private :: matmult_int,matmult_int8,matmult_real,matmult_dble
    private :: pivoting_vec_int,pivoting_vec_int8,pivoting_vec_real,pivoting_vec_dble
    private :: pivoting_mat_int,pivoting_mat_int8,pivoting_mat_real,pivoting_mat_dble
    private :: inverse_int,inverse_int8,inverse_real,inverse_dble
    private :: linreg_int,linreg_int8,linreg_real,linreg_dble
    private :: polynom_fit_int,polynom_fit_int8,polynom_fit_real,polynom_fit_dble
    private :: polynom_eval_int,polynom_eval_int8,polynom_eval_real,polynom_eval_dble
    
contains
    ! ***** matrix times vector functions *****
    function matmultvec_int(a,v) result(r)
        integer,intent(in),dimension(:,:) :: a
        integer,intent(in),dimension(:) :: v
        
        integer,allocatable,dimension(:) :: r
        integer :: nrows,ncols,i
        
        nrows=size(a,1)
        ncols=size(a,2)
        
        if (size(v)/=ncols) then
            print *,"Matrix columns do not match vector rows"
            call exit(1)
        end if
        
        allocate(r(1:nrows))
        r=0
        
        do i=1,nrows
            r(i)=sum(a(i,:)*v)
        end do
    end function
    
    function matmultvec_int8(a,v) result(r)
        integer(kind=8),intent(in),dimension(:,:) :: a
        integer(kind=8),intent(in),dimension(:) :: v
        
        integer(kind=8),allocatable,dimension(:) :: r
        integer :: nrows,ncols,i
        
        nrows=size(a,1)
        ncols=size(a,2)
        
        if (size(v)/=ncols) then
            print *,"Matrix columns do not match vector rows"
            call exit(1)
        end if
        
        allocate(r(1:nrows))
        r=0
        
        do i=1,nrows
            r(i)=sum(a(i,:)*v)
        end do
    end function
    
    function matmultvec_real(a,v) result(r)
        real,intent(in),dimension(:,:) :: a
        real,intent(in),dimension(:) :: v
        
        real,allocatable,dimension(:) :: r
        integer :: nrows,ncols,i
        
        nrows=size(a,1)
        ncols=size(a,2)
        
        if (size(v)/=ncols) then
            print *,"Matrix columns do not match vector rows"
            call exit(1)
        end if
        
        allocate(r(1:nrows))
        r=0
        
        do i=1,nrows
            r(i)=sum(a(i,:)*v)
        end do
    end function
    
    function matmultvec_dble(a,v) result(r)
        double precision,intent(in),dimension(:,:) :: a
        double precision,intent(in),dimension(:) :: v
        
        double precision,allocatable,dimension(:) :: r
        integer :: nrows,ncols,i
        
        nrows=size(a,1)
        ncols=size(a,2)
        
        if (size(v)/=ncols) then
            print *,"Matrix columns do not match vector rows"
            call exit(1)
        end if
        
        allocate(r(1:nrows))
        r=0
        
        do i=1,nrows
            r(i)=sum(a(i,:)*v)
        end do
    end function

    ! ***** vector times matrix functions *****
    function vecmultmat_int(v,a) result(r)
        integer,intent(in),dimension(:) :: v
        integer,intent(in),dimension(:,:) :: a
        
        integer,allocatable,dimension(:) :: r
        integer :: nrows,ncols,i
        
        nrows=size(a,1)
        ncols=size(a,2)
        
        if (size(v)/=ncols) then
            print *,"Matrix rows do not match vector columns"
            call exit(1)
        end if
        
        allocate(r(1:nrows))
        r=0
        
        do i=1,nrows
            r(i)=sum(a(i,:)*v)
        end do
    end function
    
    function vecmultmat_int8(v,a) result(r)
        integer(kind=8),intent(in),dimension(:) :: v
        integer(kind=8),intent(in),dimension(:,:) :: a
        
        integer(kind=8),allocatable,dimension(:) :: r
        integer :: nrows,ncols,i
        
        nrows=size(a,1)
        ncols=size(a,2)
        
        if (size(v)/=ncols) then
            print *,"Matrix rows do not match vector columns"
            call exit(1)
        end if
        
        allocate(r(1:nrows))
        r=0
        
        do i=1,nrows
            r(i)=sum(a(i,:)*v)
        end do
    end function
    
    function vecmultmat_real(v,a) result(r)
        real,intent(in),dimension(:) :: v
        real,intent(in),dimension(:,:) :: a
        
        real,allocatable,dimension(:) :: r
        integer :: nrows,ncols,i
        
        nrows=size(a,1)
        ncols=size(a,2)
        
        if (size(v)/=ncols) then
            print *,"Matrix rows do not match vector columns"
            call exit(1)
        end if
        
        allocate(r(1:nrows))
        r=0
        
        do i=1,nrows
            r(i)=sum(a(i,:)*v)
        end do
    end function
    
    function vecmultmat_dble(v,a) result(r)
        double precision,intent(in),dimension(:) :: v
        double precision,intent(in),dimension(:,:) :: a
        
        double precision,allocatable,dimension(:) :: r
        integer :: nrows,ncols,i
        
        nrows=size(a,1)
        ncols=size(a,2)
        
        if (size(v)/=ncols) then
            print *,"Matrix rows do not match vector columns"
            call exit(1)
        end if
        
        allocate(r(1:nrows))
        r=0
        
        do i=1,nrows
            r(i)=sum(a(i,:)*v)
        end do
    end function

    ! ***** matrix multiplication functions *****
    function matmult_int(a,b) result(r)
        integer,intent(in),dimension(:,:) :: a,b
        
        integer,allocatable,dimension(:,:) :: r
        integer :: arows,acols,brows,bcols,i,j
        
        arows=size(a,1)
        acols=size(a,2)
        brows=size(b,1)
        bcols=size(b,2)
        
        if (acols/=brows) then
            print *,"A columns do not match B rows"
            call exit(1)
        end if
        
        allocate(r(1:arows,1:bcols))
        r=0
        
        do i=1,arows
            do j=1,bcols
                r(i,j)=sum(a(i,:)*b(j,:))
            end do
        end do
    end function
    
    function matmult_int8(a,b) result(r)
        integer(kind=8),intent(in),dimension(:,:) :: a,b
        
        integer(kind=8),allocatable,dimension(:,:) :: r
        integer :: arows,acols,brows,bcols,i,j
        
        arows=size(a,1)
        acols=size(a,2)
        brows=size(b,1)
        bcols=size(b,2)
        
        if (acols/=brows) then
            print *,"A columns do not match B rows"
            call exit(1)
        end if
        
        allocate(r(1:arows,1:bcols))
        r=0
        
        do i=1,arows
            do j=1,bcols
                r(i,j)=sum(a(i,:)*b(j,:))
            end do
        end do
    end function
    
    function matmult_real(a,b) result(r)
        real,intent(in),dimension(:,:) :: a,b
        
        real,allocatable,dimension(:,:) :: r
        integer :: arows,acols,brows,bcols,i,j
        
        arows=size(a,1)
        acols=size(a,2)
        brows=size(b,1)
        bcols=size(b,2)
        
        if (acols/=brows) then
            print *,"A columns do not match B rows"
            call exit(1)
        end if
        
        allocate(r(1:arows,1:bcols))
        r=0
        
        do i=1,arows
            do j=1,bcols
                r(i,j)=sum(a(i,:)*b(j,:))
            end do
        end do
    end function
    
    function matmult_dble(a,b) result(r)
        double precision,intent(in),dimension(:,:) :: a,b
        
        double precision,allocatable,dimension(:,:) :: r
        integer :: arows,acols,brows,bcols,i,j
        
        arows=size(a,1)
        acols=size(a,2)
        brows=size(b,1)
        bcols=size(b,2)
        
        if (acols/=brows) then
            print *,"A columns do not match B rows"
            call exit(1)
        end if
        
        allocate(r(1:arows,1:bcols))
        r=0
        
        do i=1,arows
            do j=1,bcols
                r(i,j)=sum(a(i,:)*b(j,:))
            end do
        end do
    end function
    
    ! ***** pivoting to solve a system of equations *****
    function pivoting_vec_int(a,v) result(r)
        integer,intent(in),dimension(:,:) :: a
        integer,intent(in),dimension(:) :: v
        
        double precision,allocatable,dimension(:) :: r
        
        r=pivoting_vec_dble(dble(a),dble(v))
    end function
    
    function pivoting_vec_int8(a,v) result(r)
        integer(kind=8),intent(in),dimension(:,:) :: a
        integer(kind=8),intent(in),dimension(:) :: v
        
        double precision,allocatable,dimension(:) :: r
        
        r=pivoting_vec_dble(dble(a),dble(v))
    end function
    
    function pivoting_vec_real(a,v) result(r)
        real,intent(in),dimension(:,:) :: a
        real,intent(in),dimension(:) :: v
        
        double precision,allocatable,dimension(:) :: r
        
        r=pivoting_vec_dble(dble(a),dble(v))
    end function
    
    function pivoting_vec_dble(a,v) result(r)
        double precision,intent(in),dimension(:,:) :: a
        double precision,intent(in),dimension(:) :: v
        
        double precision,allocatable,dimension(:,:) :: arr
        double precision,allocatable,dimension(:) :: r,b
        integer :: na,nv,i,j
        double precision :: t
        logical :: found
        
        if (size(a,1)/=size(a,2)) then
            print *,'Matrix must be square'
            call exit(1)
        end if
        
        na=size(a,1)
        nv=size(v)
        if (na/=nv) then
            print *,'Vector and Matrix must have same number of rows'
            call exit(1)
        end if
        
        arr=a
        r=v
        
        do i=1,na
            if (arr(i,i)==0.d0) then
                found=.false.
                do j=i+1,na
                    if (arr(j,i)/=0.d0) then
                        found=.true.
                        b=arr(j,:)
                        arr(j,:)=arr(i,:)
                        arr(i,:)=b
                        t=r(j)
                        r(j)=r(i)
                        r(i)=t
                    end if
                end do
                if (.not.found) then
                    print *,'Unable to find solution'
                    call exit(1)
                end if
            end if
            
            do j=i,na
                t=arr(j,i)
                if (t/=0.d0) then
                    arr(j,:)=arr(j,:)/t
                    r(j)=r(j)/t
                    if (j/=i) then
                        arr(j,:)=arr(j,:)-arr(i,:)
                        r(j)=r(j)-r(i)
                    end if
                end if
            end do
        end do
        
        do i=na-1,1,-1
            do j=i,1,-1
                t=arr(j,i+1)
                arr(j,:)=arr(j,:)-t*arr(i+1,:)
                r(j)=r(j)-t*r(i+1)
            end do
        end do
            
        if (allocated(arr)) deallocate(arr)
        if (allocated(b)) deallocate(b)
    end function
    
    ! ***** pivoting with two matrices (required for inverse) *****
    function pivoting_mat_int(a,b) result(r)
        integer,intent(in),dimension(:,:) :: a,b
        double precision,allocatable,dimension(:,:) :: r
        
        r=pivoting_mat_dble(dble(a),dble(b))
    end function
    
    function pivoting_mat_int8(a,b) result(r)
        integer(kind=8),intent(in),dimension(:,:) :: a,b
        double precision,allocatable,dimension(:,:) :: r
        
        r=pivoting_mat_dble(dble(a),dble(b))
    end function
    
    function pivoting_mat_real(a,b) result(r)
        real,intent(in),dimension(:,:) :: a,b
        double precision,allocatable,dimension(:,:) :: r
        
        r=pivoting_mat_dble(dble(a),dble(b))
    end function
    
    function pivoting_mat_dble(a,b) result(r)
        double precision,intent(in),dimension(:,:) :: a,b
        
        double precision,allocatable,dimension(:,:) :: arr,r
        double precision,allocatable,dimension(:) :: c
        integer :: na,nb,i,j
        double precision :: t
        logical :: found
        
        if (size(a,1)/=size(a,2)) then
            print *,'Matrix must be square'
            call exit(1)
        end if
        
        na=size(a,1)
        nb=size(b,1)
        if (na/=nb) then
            print *,'Both matrices must have same number of rows'
            call exit(1)
        end if
        
        arr=a
        r=b
        i=1
        do i=1,na
            if (arr(i,i)==0.d0) then
                found=.false.
                do j=i+1,na
                    if (arr(j,i)/=0.d0) then
                        found=.true.
                        c=arr(j,:)
                        arr(j,:)=arr(i,:)
                        arr(i,:)=c
                        c=r(j,:)
                        r(j,:)=r(i,:)
                        r(i,:)=c
                    end if
                end do
                if (.not.found) then
                    print *,'Unable to find solution'
                    call exit(1)
                end if
            end if
            
            do j=i,na
                t=arr(j,i)
                if (t/=0.d0) then
                    arr(j,:)=arr(j,:)/t
                    r(j,:)=r(j,:)/t
                    if (j/=i) then
                        arr(j,:)=arr(j,:)-arr(i,:)
                        r(j,:)=r(j,:)-r(i,:)
                    end if
                end if
            end do
        end do
        
        do i=na-1,1,-1
            do j=i,1,-1
                t=arr(j,i+1)
                arr(j,:)=arr(j,:)-t*arr(i+1,:)
                r(j,:)=r(j,:)-t*r(i+1,:)
            end do
        end do
           
        if (allocated(arr)) deallocate(arr)
        if (allocated(c)) deallocate(c)
    end function
    
    ! ***** matrix inverse *****
    function inverse_int(a) result(r)
        integer,intent(in),dimension(:,:) :: a
        double precision,allocatable,dimension(:,:) :: r
        
        r=inverse_dble(dble(a))
    end function
    
    function inverse_int8(a) result(r)
        integer(kind=8),intent(in),dimension(:,:) :: a
        double precision,allocatable,dimension(:,:) :: r
        
        r=inverse_dble(dble(a))
    end function
    
    function inverse_real(a) result(r)
        real,intent(in),dimension(:,:) :: a
        double precision,allocatable,dimension(:,:) :: r
        
        r=inverse_dble(dble(a))
    end function
    
    function inverse_dble(a) result(r)
        double precision,intent(in),dimension(:,:) :: a
        double precision,allocatable,dimension(:,:) :: r,ident
        
        integer :: nr,nc,i
        
        nr=size(a,1)
        nc=size(a,2)
        if (nr/=nc) then
            print *,"Rows and columns must have the same size"
            call exit(1)
        end if
        
        allocate(r(1:nr,1:nc))
        allocate(ident(1:nr,1:nc))
        ident=0.d0
        do i=1,nr
            ident(i,i)=1.d0
        end do
        
        r=pivoting_mat_dble(a,ident)
    end function
        
    ! ***** Linear Regression functions ******
    function linreg_int(x,y,mask,mtarg,btarg) result(r)
        integer,intent(in),dimension(:) :: x,y
        logical,optional,intent(in),dimension(:) :: mask
        double precision,intent(in),optional :: mtarg,btarg
        
        double precision,dimension(16) :: r
        double precision :: mt,bt
        
        mt=1.d0
        if (present(mtarg)) mt=mtarg
        bt=0.d0
        if (present(btarg)) bt=btarg
        
        if (present(mask)) then
            r=linreg_dble(dble(x),dble(y),mask=mask,mtarg=mt,btarg=bt)
        else
            r=linreg_dble(dble(x),dble(y),mtarg=mt,btarg=bt)
        end if
    end function
    
    function linreg_int8(x,y,mask,mtarg,btarg) result(r)
        integer(kind=8),intent(in),dimension(:) :: x,y
        logical,optional,intent(in),dimension(:) :: mask
        double precision,intent(in),optional :: mtarg,btarg
        
        double precision,dimension(16) :: r
        double precision :: mt,bt
        
        mt=1.d0
        if (present(mtarg)) mt=mtarg
        bt=0.d0
        if (present(btarg)) bt=btarg
        
        if (present(mask)) then
            r=linreg_dble(dble(x),dble(y),mask=mask,mtarg=mt,btarg=bt)
        else
            r=linreg_dble(dble(x),dble(y),mtarg=mt,btarg=bt)
        end if
    end function
    
    function linreg_real(x,y,mask,mtarg,btarg) result(r)
        real,intent(in),dimension(:) :: x,y
        logical,optional,intent(in),dimension(:) :: mask
        double precision,intent(in),optional :: mtarg,btarg
        
        double precision,dimension(16) :: r
        double precision :: mt,bt
        
        mt=1.d0
        if (present(mtarg)) mt=mtarg
        bt=0.d0
        if (present(btarg)) bt=btarg
        
        if (present(mask)) then
            r=linreg_dble(dble(x),dble(y),mask=mask,mtarg=mt,btarg=bt)
        else
            r=linreg_dble(dble(x),dble(y),mtarg=mt,btarg=bt)
        end if
    end function
    
    function linreg_dble(x,y,mask,mtarg,btarg) result(r)
        double precision,intent(in),dimension(:) :: x,y
        double precision,intent(in),optional :: mtarg,btarg
        logical,optional,intent(in),dimension(:) :: mask
        logical,allocatable,dimension(:) :: msk
        
        double precision,dimension(16) :: r
        double precision :: n,sumx,sumy,sumxy,sumx2,sumy2,Sxy,Sxx,Syy,Sec
        double precision :: mt,bt
        
        if (present(mask)) then
            msk=mask
            n=dble(count(mask))
        else
            n=dble(size(x))
            allocate(msk(1:int(n)))
            msk=.true.
        end if
        
        mt=1.d0
        if (present(mtarg)) mt=mtarg
        bt=0.d0
        if (present(btarg)) bt=btarg
        
        sumx=sum(x,mask)                              
        sumx2=sum(x*x,mask)                           
        sumy=sum(y,mask)                              
        sumy2=sum(y*y,mask)                           
        sumxy=sum(x*y)                                
        
        Sxy=sumxy-sumx*sumy/n                         
        Syy=sumy2-sumy*sumy/n                         
        Sxx=sumx2-sumx*sumx/n
        
        r(1)=n                                                          !number of points
        r(2)=n-2.d0                                                     !degrees of freedom
        r(3)=Sxy/Sxx                                                    !gradient
        Sec=sqrt((Syy-r(3)*Sxy)/(n-2.d0))
        r(4)=sqrt(Sec*Sec/Sxx)                                          !Standard error in the gradient
        r(5)=mt                                                         !target value for gradient
        r(6)=(r(3)-mt)/r(4)                                             !t-score for gradient
        r(7)=bi(0.5d0*r(2),0.5d0,r(2)/(r(2)+r(6)**2.d0))                   !p-value for gradient
        if (r(7)>0.5d0) r(7)=1.d0-r(7)
        !r(7)=2.d0*r(7)
        
        r(8)=(sumx2*sumy-sumx*sumxy)/(n*sumx2-sumx*sumx)                !intercept
        r(9)=sqrt(Sec*Sec*sumx2/(n*Sxx))                                !Standard error in the intercept
        r(10)=bt
        r(11)=(r(8)-bt)/r(9)                                            !t-score for intercept
        r(12)=bi(0.5d0*r(2),0.5d0,r(2)/(r(2)+r(11)**2.d0))                 !p-value for intercept
        if (r(12)>0.5d0) r(12)=1.d0-r(12)
        !r(12)=2.d0*r(12)
        
        r(13)=Sec                                                       !standard error
        r(14)=sqrt(r(3)*Sxy/Syy)                                        !correlation coefficient
        r(15)=r(14)*sqrt(r(2))/sqrt(1.d0-r(14)**2.d0)                      !t-score for the correlation coefficient
        r(16)=bi(0.5d0*r(2),0.5d0,r(2)/(r(2)+r(15)**2.d0))                 !p-value for the correlation coefficient
        if (r(16)>0.5d0) r(16)=1.d0-r(16)
        r(16)=2.d0*r(16)
        
    end function
    
    ! ***** Polynomial fitting functions *****
    subroutine polynom_fit_int(x,y,order,c,mask,Se)
        integer,intent(in),dimension(:) :: x,y
        integer,intent(in) :: order
        double precision,intent(out),dimension(:) :: c
        logical,intent(in),optional,dimension(:) :: mask
        double precision,intent(out),optional :: Se
        
        double precision :: S
        
        if (present(mask)) then
            call polynom_fit_dble(dble(x),dble(y),order,c,mask,S)
        else
            call polynom_fit_dble(dble(x),dble(y),order,c,Se=S)
        end if
        
        if (present(Se)) Se=S
    end subroutine
    
    subroutine polynom_fit_int8(x,y,order,c,mask,Se)
        integer(kind=8),intent(in),dimension(:) :: x,y
        integer,intent(in) :: order
        double precision,intent(out),dimension(:) :: c
        logical,intent(in),optional,dimension(:) :: mask
        double precision,intent(out),optional :: Se
        
        double precision :: S
        
        if (present(mask)) then
            call polynom_fit_dble(dble(x),dble(y),order,c,mask,S)
        else
            call polynom_fit_dble(dble(x),dble(y),order,c,Se=S)
        end if
        
        if (present(Se)) Se=S
    end subroutine
    
    subroutine polynom_fit_real(x,y,order,c,mask,Se)
        real,intent(in),dimension(:) :: x,y
        integer,intent(in) :: order
        double precision,intent(out),dimension(:) :: c
        logical,intent(in),optional,dimension(:) :: mask
        double precision,intent(out),optional :: Se
        
        double precision :: S
        
        if (present(mask)) then
            call polynom_fit_dble(dble(x),dble(y),order,c,mask,S)
        else
            call polynom_fit_dble(dble(x),dble(y),order,c,Se=S)
        end if
        
        if (present(Se)) Se=S
    end subroutine
    
    subroutine polynom_fit_dble(x,y,order,c,mask,Se)
        double precision,intent(in),dimension(:) :: x,y
        integer,intent(in) :: order
        double precision,intent(out),dimension(:) :: c
        logical,intent(in),optional,dimension(:) :: mask
        double precision,intent(out),optional :: Se
        
        integer :: n
        integer :: i,j
        double precision,dimension(1:order+1,1:order+1) :: A
        double precision,dimension(1:order+1) :: b
        double precision,allocatable,dimension(:) :: x1,y1
        double precision,allocatable,dimension(:) :: d
        
        if (size(x)/=size(y)) then
            print *,"X and Y arrays must have the same size"
            call exit(1)
        end if
        
        if (present(mask)) then
            x1=pack(x,mask)
            y1=pack(y,mask)
        else
            x1=x
            y1=y
        end if
        n=size(x1)
        c=0.d0
        
        do i=1,order+1
            do j=1,order+1
                A(i,j)=sum(x1**(i+j-2))
            end do
            b(i)=sum(x1**(i-1)*y1)
        end do
        
        c=pivoting_vec_dble(A,b)
        
        if (present(Se)) then
            allocate(d(1:n))
            do i=1,n
                d(i)=polynom_eval_dble(x(i),c)-y(i)
            end do
            Se=sqrt((sum(d**2)-((sum(d)**2)/dble(n)))/dble(n-1))
            if (allocated(d)) deallocate(d)
        end if
        
        if (allocated(x1)) deallocate(x1)
        if (allocated(y1)) deallocate(y1)
        
    end subroutine
    
    ! ***** polynomial evaluation *****
    function polynom_eval_int(x,c) result(r)
        integer,intent(in) :: x
        double precision,intent(in),dimension(:) :: c
        
        double precision :: r
        integer :: i,n
        
        n=size(c)
        r=0.d0
        do i=1,n
            r=r+c(i)*dble(x)**(i-1)
        end do
    end function
    
    function polynom_eval_int8(x,c) result(r)
        integer(kind=8),intent(in) :: x
        double precision,intent(in),dimension(:) :: c
        
        double precision :: r
        integer :: i,n
        
        n=size(c)
        r=0.d0
        do i=1,n
            r=r+c(i)*dble(x)**(i-1)
        end do
    end function
    
    function polynom_eval_real(x,c) result(r)
        real,intent(in) :: x
        double precision,intent(in),dimension(:) :: c
        
        double precision :: r
        integer :: i,n
        
        n=size(c)
        r=0.d0
        do i=1,n
            r=r+c(i)*dble(x)**(i-1)
        end do
    end function
    
    function polynom_eval_dble(x,c) result(r)
        double precision,intent(in) :: x
        double precision,intent(in),dimension(:) :: c
        
        double precision :: r
        integer :: i,n
        
        n=size(c)
        r=0.d0
        do i=1,n
            r=r+c(i)*x**(i-1)
        end do
    end function
    
end module
