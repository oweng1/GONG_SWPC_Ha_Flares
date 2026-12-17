module stats
    !this module contains various statistics functions
    implicit none
    
    !gammq, gser, gammln, gcf, betai, betacf,probks and kolmogorov_smirnov were taken and
    !slightly modified from:
    !William H. Press, Saul A. Teukolsky, William T. Vetterling, Brian P. Flannery (1992). Numerical Recipes in Fortran 77 2nd(ed). Cambridge [u.a.]: Cambridge University Press.
    !For details on these functions see relevant section in this book
    
contains
    function gammln(xx) result(r)
        double precision,intent(in) :: xx
        double precision :: r
        
        integer :: j
        double precision :: ser,stp,tmp,x,y
        double precision,dimension(6) :: cof
        
        cof=(/76.18009172947146d0,-86.50532032941677d0,24.01409824083091d0,-1.231739572450155d0,.1208650973866179d-2, &
            -.5395239384953d-5/)
        stp=2.5066282746310005d0
        
        x=xx
        y=x
        tmp=x+5.5d0
        tmp=(x+0.5d0)*log(tmp)-tmp
        ser=1.000000000190015d0
        do j=1,6
            y=y+1.d0
            ser=ser+cof(j)/y
        end do
        r=tmp+log(stp*ser/x)
    end function
    
    subroutine gser(gamser,a,x,gln)
        double precision,intent(out) :: gamser,gln
        double precision,intent(in) :: a,x
        
        integer,parameter :: itmax=100
        double precision,parameter :: eps=3.d-7
        integer :: n
        double precision :: ap,del,dsum
        
        gln=gammln(a)
        ap=a
        dsum=1.d0/a
        del=dsum
        do n=1,itmax
            ap=ap+1.d0
            del=del*x/ap
            dsum=dsum+del
            if (abs(del).lt.abs(dsum)*eps) exit
        end do
        gamser=dsum*exp(-x+a*log(x)-gln)
    end subroutine
    
    subroutine gcf(gammcf,a,x,gln)
        double precision,intent(inout) ::gammcf,gln
        double precision,intent(in) :: a,x
        
        integer,parameter :: itmax=100
        double precision,parameter :: eps=3.d-7,fpmin=1.d-30   
        integer :: i
        double precision :: an,b,c,d,del,h
        
        gln=gammln(a)
        b=x+1.d0-a
        c=1.d0/fpmin
        d=1.d0/b
        h=d
        do i=1,itmax
            an=-dble(i)*(dble(i)-a)
            b=b+2.d0
            d=an*d+b
            if (abs(d)<fpmin) d=fpmin
            c=b+an/c
            if (abs(c)<fpmin) c=fpmin
            d=1.d0/d
            del=d*c
            h=h*del
            if (abs(del-1.d0)<eps) exit
        end do
        gammcf=exp(-x+a*log(x)-gln)*h
    end subroutine
    
    function gammq(a,x) result(r)
        double precision,intent(in) :: a,x
        
        double precision :: r
        double precision :: gamser,gln
        
        if (x<a+1.d0) then
            call gser(gamser,a,x,gln)
            r=1.d0-gamser
        else
            call gcf(r,a,x,gln)
        end if
    end function
    
    function normalcdf(x) result(r)
        !compute the normal distribution cumulative ditribution function up to value of x
        
        double precision,intent(in) :: x                                !value to compute area of normal distribution up to
        
        double precision :: r                                           !area under normal distribution up to x
        
        r=0.5d0*(1.d0+erf(x/sqrt(2.d0)))                                !compute the area
    end function
    
    function diffnormalcdf(x) result(r)
        !derivative of the normal cdf at x
        
        double precision,intent(in) :: x                                !value to compute the derivative at
        double precision,parameter :: dx=1.d-7                          !step size for dx
        double precision :: r                                           !derivative to return
        
        r=(normalcdf(x+dx)-normalcdf(x))/dx                             !compute the derivative
    end function
    
    function invnormalcdf(p) result(r)
        !computes the inverse normal cdf using the newton-raphson method
        
        double precision,intent(in) :: p                                !probability to compute the inverse cdf at
        
        double precision :: r                                           !result to return
        double precision :: lastr                                       !last value computed in iteration
        integer,parameter :: maxi=100                                   !maximum number of iterations
        integer :: i                                                    !counting variables
        
        r=0.d0                                                          !set r to zero
        lastr=0.d0                                                      !set last r to zero
        
        do i=1,maxi                                                     !interate up to maxi times
            r=lastr-(normalcdf(lastr)-p)/diffnormalcdf(lastr)           !compute inverse cdf at lastr
            if (abs(lastr-r)<=1.d-6) exit                               !if lastr-r less than 1x10^-6 then it has converged and exit the loop
            lastr=r
        end do
    end function
    
    function betai(a,b,x) result(r)
        double precision,intent(in) :: a,b,x
        
        double precision :: r
        double precision :: bt
        !USES betacf,gammln
        !Returns the incomplete beta function Ix (a, b).
        
        if (x<=0.d0 .or. x>1.d0) then
            r=-1.d0
        else
            if (x==0.d0 .or. x==1.d0) then
                bt=0.d0
            else
                !Factors in front of the continued fraction.
                bt=exp(gammln(a+b)-gammln(a)-gammln(b)+a*log(x)+b*log(1.-x))
            endif
            if (x<=(a+1.d0)/(a+b+2.d0)) then
                r=bt*betacf(a,b,x)/a
            else
                r=1.d0-bt*betacf(b,a,1.d0-x)/b
            endif
        end if
    end function
    
    function betacf(a,b,x) result(r)
        double precision :: a,b,x
        integer,parameter :: MAXIT=100
        double precision :: r
        double precision,parameter :: EPS=3.d-7,FPMIN=1.d-30
        
        !Used by betai: Evaluates continued fraction for incomplete beta function by modified Lentz’s method.
        integer :: m,m2
        double precision :: aa,c,d,del,h,qab,qam,qap
        
        !These q’s will be used in factors that occur in the coefficients
        qab=a+b
        qap=a+1.d0
        qam=a-1.d0
        
        !First step of Lentz’s method.
        c=1.d0
        d=1.d0-qab*x/qap
        if (abs(d)<FPMIN) d=FPMIN
        d=1./d
        h=d
        
        do m=1,MAXIT
            m2=2*m
            aa=dble(m)*(b-dble(m))*x/((qam+dble(m2))*(a+dble(m2)))
            !One step (the even one) of the recurrence.
            d=1.d0+aa*d
            if (abs(d)<FPMIN)   d=FPMIN
            c=1.d0+aa/c
            if(abs(c)<FPMIN)c=FPMIN
            d=1.d0/d
            h=h*d*c
            aa=-(a+dble(m))*(qab+dble(m))*x/((a+dble(m2))*(qap+dble(m2)))
            !Next step of the recurrence (the odd one).
            d=1.d0+aa*d
            if (abs(d)<FPMIN) d=FPMIN
            c=1.d0+aa/c
            if(abs(c)<FPMIN)c=FPMIN
            d=1.d0/d
            del=d*c
            h=h*del
            if (abs(del-1.d0)<EPS) exit
        enddo
        r=h
    end function

    !sorting functions
    recursive subroutine sort(a,first,last)
        !sort an array in element range first, last. a is replaced with sorted elements
        
        double precision,intent(inout),dimension(:) :: a                !the array to sort
        integer,intent(in) :: first,last                                !the first and last element in the array to sort
        
        double precision :: x,t                                         !the element in the middle of first and last
        integer :: i,j                                                  !counting variables
        
        x=a((first+last)/2)                                             !get the mid element
        i=first                                                         !set i to the first element to sort
        j=last                                                          !set j to the last element to sort
        do                                                              !start looping
            do while (a(i)<x)                                           !loop while ith element less than x
                i=i+1                                                   !incerement i
            end do
            do while (x<a(j))                                           !loop while jth element greater than x                                       
                j=j-1                                                   !decerement j
            end do
            if (i>=j) exit                                              !if i less than or equal to j exit the loop
            !swap a(i) and a(j)
            t=a(i)                                                      
            a(i)=a(j)
            a(j)=t
            i=i+1                                                       !increment i
            j=j-1                                                       !decrement j
        end do
        if (first<i-1) call sort(a,first,i-1)                           !if first is less than i-1 then sort a elements from first to i-1
        if (j+1<last) call sort(a,j+1,last)                             !if last is greater than j+1 then sort a elements from j+1 to last
    end subroutine
    
    recursive subroutine sort2(a,b,first,last)
        !sort an two arrays a, b on element a in element range first, last. a and b are replaced with sorted elements
        
        double precision,intent(inout),dimension(:) :: a,b              !the arrays to sort
        integer,intent(in) :: first,last                                !the first and last element in the array to sort
                                                                        
        double precision :: x,t                                         !the element in the middle of first and last
        integer :: i,j                                                  !counting variables
                                                                        
        x=a((first+last)/2)                                             !get the mid element
        i=first                                                         !set i to the first element to sort
        j=last                                                          !set j to the last element to sort
        do                                                              !start looping
            do while (a(i)<x)                                           !loop while ith element less than x
                i=i+1                                                   !incerement i
            end do                                                      
            do while (x<a(j))                                           !loop while jth element greater than x          
                j=j-1                                                   !decerement j
            end do                                                      
            if (i>=j) exit                                              !if i less than or equal to j exit the loop
            !swap a(i) with a(j) and b(i) with b(j)
            t=a(i)
            a(i)=a(j)
            a(j)=t
            t=b(i)
            b(i)=b(j)
            b(j)=t
            
            i=i+1                                                       !increment i
            j=j-1                                                       !decrement j
        end do                                                          
        if (first<i-1) call sort2(a,b,first,i-1)                        !if first is less than i-1 then sort a elements from first to i-1
        if (j+1<last) call sort2(a,b,j+1,last)                          !if last is greater than j+1 then sort a elements from j+1 to last
    end subroutine
    
    !search functions
    function search_sorted_array(a,x) result(r)
        !search sorted array a for value x
        
        double precision,intent(in),dimension(:) :: a                   !the array to search
        double precision :: x                                           !the value to search for
        
        integer :: r                                                    !element in array that contains x
        integer :: n                                                    !size of array a
        integer :: start,finish,mid                                     !start, finish and mid element
        
        r=0                                                             !set to r is zero
        n=size(a)                                                       !get size of a
        start=1                                                         !set start to 1
        finish=n                                                        !set finish to n
        
        if (x<a(1) .or. x>a(n)) return                                  !if x less than first element and x greater than last element then exit the subroutine
        
        do                                                              !start looping
            if (x==a(start)) then                                       !if x equals start element then set r to start and exit the loop
                r=start
                exit
            end if
            if (x==a(finish)) then                                      !if x equals finish element then set r to finish and exit the loop
                r=start
                exit
            end if
            
            if (start==finish .or. finish==start+1) exit                !if start equals finish or finish equals start+1 then exit the loop 
            mid=(start+finish)/2                                        !compute mid element
            if (x==a(mid)) then                                         !if x equals value of mid element set r to mid and exit the loop
                r=mid
                exit
            end if
            
            if (x<a(mid)) then                                          !if x is less the mid element of a
                finish=mid                                              !set finish to mid
            else
                start=mid                                               !otherwise set start to mid
            end if
        end do
    end function
    
    function find_nearest(a,x) result(r)
        !find the nearest element in an array that has value x (does not need to be sorted
        
        double precision,intent(in),dimension(:) :: a                   !the array to search
        double precision,intent(in) :: x                                !the value to search for
        
        integer :: r                                                    !the element index to return
        double precision,allocatable,dimension(:) :: d                  !difference array
        
        d=abs(x-a)                                                      !find absolute difference between x and array elements
        r=minloc(d,1)                                                   !find the minimum element in d
        if (allocated(d)) deallocate(d)                                 !deallocate d
    end function
    
    !rebin chi2 data
    subroutine rebinchi2data(in1,in2,out1,out2)
        !this routine rebins data for a chi-squared test ensuring both data sets have at least 5 counts in each category.
        
        double precision,intent(in),dimension(:) :: in1,in2             !the two input arrays
        double precision,intent(out),allocatable,dimension(:) :: out1,out2  !the two output arrays
        
        integer :: inn,outn                                             !size of input and output arrays
        integer :: i                                                    !counting variable
        double precision,allocatable,dimension(:) :: a,b                !working arrays
        logical,allocatable,dimension(:) :: mask                        !elements in arrays to keep
        
        !deallocate out arrays if they are allocated
        if (allocated(out1)) deallocate(out1)
        if (allocated(out2)) deallocate(out2)
        
        inn=size(in1)                                                   !get size of input arrays 
        allocate(mask(inn))                                             !set mask array to size inn
        mask=in1/=0.d0 .and. in2/=0.d0                                  !set mask to false for elements that are both zero
        
        !pack the array with mask values that are true
        a=pack(in1,mask=mask)
        b=pack(in2,mask=mask)
        deallocate(mask)
        
        outn=size(a)                                                    !set output array size to a
        call sort2(a,b,1,outn)                                          !sort arrays on array a
        allocate(mask(outn),source=.true.)                              !allocate mask to size of array a and set to true
        do i=1,outn-1                                                   !go through each element except last
            if (a(i)<=5.d0) then                                        !if ith a element is less than 5 then
                mask(i)=.false.                                         !set ith element of mask to false
                a(i+1)=a(i+1)+a(i)                                      !add ith a to i+1th a
                b(i+1)=b(i+1)+b(i)                                      !add ith b to i+1th b
            end if
        end do
        !pack the array with mask values that are true
        a=pack(a,mask)
        b=pack(b,mask)
        deallocate(mask)
        
        outn=size(a)                                                    !set output array size to a
        call sort2(b,a,1,outn)                                          !sort arrays on array b
        allocate(mask(outn),source=.true.)                              !allocate mask to size of array b and set to true
        do i=1,outn-1                                                   !go through each element except last
            if (b(i)<=5.d0) then                                        !if ith b element is less than 5 then
                mask(i)=.false.                                         !set ith element of mask to false
                a(i+1)=a(i+1)+a(i)                                      !add ith a to i+1th a
                b(i+1)=b(i+1)+b(i)                                      !add ith b to i+1th b
            end if
        end do
        !pack the array with mask values that are true
        a=pack(a,mask)
        b=pack(b,mask)
        deallocate(mask)
        outn=size(a)                                                    !set output array size to a
        
        allocate(out1,source=a)                                         !set out1 to a
        allocate(out2,source=b)                                         !set out2 to b
        
        if (allocated(a)) deallocate(a)                                 !deallocate out1
        if (allocated(b)) deallocate(b)                                 !deallocate out2
    end subroutine
    
    subroutine chi2test(constraints,observed,expected,chi2,df,prob)
        !commpute the chi-squared statistic, degrees of freedom and p-value for two categorized distributions
        
        integer,intent(in) :: constraints                               !number of constraints on the distributions
        double precision,intent(in),dimension(:) :: observed,expected   !the two distributions to compare
        double precision,intent(out) :: chi2,df,prob                    !the chi-squared statistics, degress of freedom and probability
        
        double precision  :: R,S,ocoeff,ecoeff                          !sum of the observed distribution, sum of the observed distribution and coefficients for calculations
        double precision,allocatable,dimension(:) :: o,e                !rebinned distributions
        
        call rebinchi2data(observed,expected,o,e)                       !rebin the distributions
        R=sum(o)                                                        !compute R
        S=sum(e)                                                        !compute S
        ocoeff=sqrt(S/R)                                                !compute first coefficient
        ecoeff=sqrt(R/S)                                                !compute second coefficient
        
        df=size(o)-constraints                                          !get degrees of freedom
        chi2=sum(((ocoeff*o-ecoeff*e)**2)/(o+e))                        !compute chi-squred statistics
        prob=gammq(0.5d0*df,0.5d0*chi2)                                 !compute p-value
    end subroutine
    
    !quantile-quantie based on normal distribution
    subroutine normal_qq_plot(x,obsz,expz)
        !compute normal quantile-quantile plot a distribution
        
        double precision,intent(in),dimension(:) :: x                   !the distribution to compare
        double precision,intent(out),allocatable,dimension(:) :: obsz,expz  !the observed and expected cdf
        
        integer :: n,i                                                  !size of x, counting variables
        double precision :: mu,sigma                                    !mean and standard deviation of x
        double precision :: step,prob                                   !step size and probability
        
        !deallocate output arrays
        if (allocated(obsz)) deallocate(obsz)
        if (allocated(expz)) deallocate(expz)
        
        n=size(x)                                                       !get size of x
        allocate(obsz(n))                                               !allocate obsz to size of x
        mu=sum(x)/dble(n)                                               !compute mean of x
        sigma=sqrt(sum((x-mu)**2)/dble(n-1))                            !compute standard deviation of x
        obsz=(x-mu)/sigma                                               !normalize obsz
        call sort(obsz,1,n)                                             !sort obsz
        allocate(expz(n))                                               !allocate expz to size of x
        step=1.d0/dble(n+1)                                             !set the probability step size
        do i=1,n                                                        !go through n
            prob=dble(i)*step                                           !get expected probability for ith value
            expz(i)=invnormalcdf(prob)                                  !compute the expected value from the probability
        end do
    end subroutine
    
    !wilcoxon signed rank test
    subroutine wilcoxon_signed_rank(a,b,w,prob)
        double precision,intent(in),dimension(:) :: a,b
        double precision,intent(out) :: w,prob
        
        double precision,allocatable,dimension(:) :: s,a1,b1,diff
        logical,allocatable,dimension(:) :: mask
        double precision,allocatable,dimension(:) :: rnk
        integer :: i,j,n,ntied,last
        double precision :: st
        double precision :: wp,wm
        double precision :: mu,sigma,cor,z
        
        prob=0.d0
        w=0.d0
        mask=a/=b
        a1=pack(a,mask=mask)
        b1=pack(b,mask=mask)
        n=size(a1)
        
        diff=a1-b1
        allocate(s(n),source=0.d0)
        where (diff<0.d0)
            s=-1.d0
        elsewhere
            s=1.d0
        end where
        diff=abs(diff)
        call sort2(diff,s,1,n)
        allocate(rnk(n))
        do i=1,n
            rnk(i)=dble(i)
        end do
        
        ntied=0
        i=1
        do while(i<n)
            st=rnk(i)
            last=i
            do j=i+1,n
                if (diff(i)==diff(j)) then
                    st=st+rnk(j)
                    last=j
                else
                    exit
                end if
            end do
            if (last>i) then
                rnk(i:last)=st/dble(1+last-i)
                ntied=ntied+1+last-i
            end if
            i=last+1
        end do
        
        wp=sum(rnk,mask=s>0.0)
        wm=sum(rnk,mask=s<0.0)
        w=wp
        if (wm<w) w=wm
        mu=dble(n*(n+1))/4.d0
        cor=0.d0
        do i=1,ntied
            cor=cor+dble(i**3-i)
        end do
        cor=cor/48.d0
        sigma=sqrt((n*(n+1)*(2*n+1)/24.d0)-cor)
        z=(w-mu+0.5d0)/sigma
        prob=normalcdf(z)
        prob=2.d0*min(prob,1.d0-prob)
    end subroutine
    
    function probks(alam) result(r)
        double precision,intent(in) :: alam
        
        double precision :: r
        double precision,parameter :: eps1=0.001d0,eps2=1.d-8
        integer :: j
        double precision :: a2,fac,term,termbf
        
        a2=-2.d0*alam**2
        fac=2.d0
        r=0.d0
        termbf=0.d0
        do j=1,100
            term=fac*exp(a2*dble(j)**2)
            r=r+term
            if (abs(term)<=eps1*termbf .or. abs(term)<=eps2*r) return
            fac=-fac
            termbf=abs(term)
        end do
        r=1.d0
    end function
    
    subroutine kolmogorov_smirnov(a,b,d,prob)
        double precision,intent(in),dimension(:) :: a,b
        double precision,intent(out) :: d,prob
        
        double precision,allocatable,dimension(:) :: data1,data2
        integer :: n1,n2,j1,j2
        double precision :: n,d1,d2,dt,fn1,fn2
        
        data1=a
        data2=b
        n1=size(data1)
        n2=size(data2)
        call sort(data1,1,n1)
        call sort(data2,1,n2)
        j1=1
        j2=1
        fn1=0.d0
        fn2=0.d0
        d=0.d0
        do while (j1<=n1 .and. j2<=n2)
            d1=data1(j1)
            d2=data2(j2)
            if (d1<=d2) then
                fn1=dble(j1)/dble(n1)
                j1=j1+1
            end if
            if (d2<=d1) then
                fn2=dble(j2)/dble(n2)
                j2=j2+1
            end if
            dt=abs(fn2-fn1)
            if (dt>d) d=dt
        end do
        n=sqrt(dble(n1)*dble(n2)/dble(n1+n2))
        prob=probks((n+0.12d0+0.11d0/n)*d)
        
        if (allocated(data1)) deallocate(data1)
        if (allocated(data2)) deallocate(data2)
    end subroutine
end module
