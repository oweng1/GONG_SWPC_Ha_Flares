!Written by Owen Giersch
!Module is supplied as is without any guarantee

module anglefuncs
    implicit none
    double precision,parameter :: rpd=0.0174532925199433d0,pi=3.1415926535897932384626d0
    
contains
    elemental function hav(theta) result(r)
        !haversine function
        double precision,intent(in) :: theta
        double precision :: r
        
        r=sin(theta/2.d0)**2
    end function
    
    elemental function archav(x) result(r)
        !arc haversine function
        double precision,intent(in) :: x
        double precision :: r
        
        r= 2.d0*asin(sqrt(x))
    end function
    
    elemental function angulardistance(B1, L1, B2, L2) result(r)
        !compute the angular distance between two sets of lat, lon 
        double precision,intent(in) :: B1,L1,B2,L2  !first lat, lon and second lat,lon (in radians)
        double precision :: dB,dL,r                 !change in lat, change in lon and result (in radians)
        
        dB = B2 - B1    !compute db
        dL = L2 - L1    !compute dL
        !comute angular distance
        r=archav(hav(dB)+cos(B1)*cos(B2)*hav(dL))
    end function

    elemental function radians(a) result(r)
        !conver degrees to radians
        double precision,intent(in) :: a
        double precision :: r
        
        r=a*rpd
    end function
    
    elemental function degrees(a) result(r)
        !convert radians to degrees
        double precision,intent(in) :: a
        double precision :: r
        
        r=a/rpd
    end function
    
    elemental function putinrange(a,unit,twotail) result(r)
        !puts a into the range 0 to unit. If twotail is supplied and true then it will put a in the range -unit/2 to unit/2.
        double precision,intent(in) :: a            !the number to put into the specified range
        double precision,intent(in) :: unit         !the maximum value
        logical,intent(in),optional :: twotail      !if supplied and true, will put a into range -unit/2 to unit/2.
        
        double precision :: r                       !return value
        
        r=mod(a,unit)                               !compute a mod unit
        if (r<0.d0) r=r+unit                        !if r is less than 0, add unit
        
        if (present(twotail)) then                  !if twotail then if r > unit/2, then r = unit/2 -r
            if (twotail) then
                if (r>unit/2.d0) r=(unit/2.d0)-r
            end if
        end if
    end function
end module
