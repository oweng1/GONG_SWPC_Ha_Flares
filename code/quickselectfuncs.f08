module quickselectfuncs
    implicit none
    
    interface swap
        module procedure :: dswap,iswap
    end interface
    
    interface quickselect
        module procedure :: dquickselect,iquickselect
    end interface
    
    private :: dswap,iswap,dquickselect,iquickselect
contains
    subroutine dswap(aa,bb)
        !swap double precision numbers aa and bb
        double precision,intent(inout) :: aa,bb
        double precision :: temp
        
        temp=aa
        aa=bb
        bb=temp
    end subroutine
    
    function dquickselect(k, arr) result(r)
        !select the kth value from lowest to highest in a supplied array using the quickselect algorithm
        
        integer,intent(in) :: k
        double precision,intent(inout),dimension(:) :: arr
        integer :: low,high,i,pivot
        double precision :: r
        
        low=1
        high=size(arr)
        
        do while(.true.)
            pivot=low
            do i=low+1,high
                if (i/=pivot) then
                    if (arr(i)<arr(pivot)) then
                        if (i>pivot+1) call swap(arr(pivot+1),arr(i))
                        call swap(arr(pivot),arr(pivot+1))
                        pivot=pivot+1
                    end if
                end if
            end do
            
            if (pivot==k) then
                r=arr(k)
                return
            elseif (k<pivot) then
                high=pivot-1
            else
                low=pivot+1
            end if
        end do
    end function
    
    subroutine iswap(aa,bb)
        !swap integer numbers aa and bb
        integer,intent(inout) :: aa,bb
        integer :: temp
        
        temp=aa
        aa=bb
        bb=temp
    end subroutine
    
    function iquickselect(k, arr) result(r)
        !select the kth value from lowest to highest in a supplied array using the quickselect algorithm
        
        integer,intent(in) :: k
        integer,intent(inout),dimension(:) :: arr
        integer :: low,high,i,pivot
        integer :: r
        
        low=1
        high=size(arr)
        
        do while(.true.)
            pivot=low
            do i=low+1,high
                if (i/=pivot) then
                    if (arr(i)<arr(pivot)) then
                        if (i>pivot+1) call swap(arr(pivot+1),arr(i))
                        call swap(arr(pivot),arr(pivot+1))
                        pivot=pivot+1
                    end if
                end if
            end do
            
            if (pivot==k) then
                r=arr(k)
                return
            elseif (k<pivot) then
                high=pivot-1
            else
                low=pivot+1
            end if
        end do
    end function
    
end module
