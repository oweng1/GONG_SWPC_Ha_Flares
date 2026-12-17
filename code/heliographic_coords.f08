module heliographic_coords
    use linalg
    use anglefuncs
    implicit none
    
    private :: get_jac_hc
contains
    subroutine get_hc(lat,lon,x,y,Rs,B0,solar_r)
        !rv is the pixel distance from centre of disk
        
        double precision,intent(out) :: lat,lon
        double precision,intent(in) :: x,y,Rs,B0,solar_r
        
        double precision :: rv,rho1,rho,theta
        
        rv=sqrt(x**2+y**2)/Rs
        rho1=solar_r*rv
        rho=asin(rho1/solar_r)-rho1
        theta=atan2(x,y)
        lat=asin(sin(B0)*cos(rho)+cos(B0)*sin(rho)*cos(-theta))
        lon=asin(sin(rho)*sin(-theta)/cos(lat))
    end subroutine
    
    subroutine get_jac_hc(jac,x,y,Rs,B0,solar_r)
        double precision,intent(out),dimension(:,:) :: jac 
        double precision,intent(in) :: x,y,Rs,B0,solar_r
        
        double precision :: lat1,lon1,lat2,lon2
        double precision :: dx,dy
        
        dx=1.d-4
        dy=1.d-4
        
        call get_hc(lat1,lon1,x+dx/2.d0,y,Rs,B0,solar_r)
        call get_hc(lat2,lon2,x-dx/2.d0,y,Rs,B0,solar_r)
        jac(:,1)=(/ (lat1-lat2)/dx,(lon1-lon2)/dx /)
        
        call get_hc(lat1,lon1,x,y+dy/2.d0,Rs,B0,solar_r)
        call get_hc(lat2,lon2,x,y-dy/2.d0,Rs,B0,solar_r)
        jac(:,2)=(/ (lat1-lat2)/dy,(lon1-lon2)/dy /)
    end subroutine
    
    subroutine compute_xy_coords(x,y,lat,lon,Rs,B0,solar_r)
        !computes the x,y coordinates from lat and lon on the solar disk
        
        double precision,intent(out) :: x,y
        double precision,intent(in) :: lat,lon,Rs,B0,solar_r
        
        double precision,dimension(2) :: f,xarr,r
        double precision,dimension(2,2) :: jac
        integer :: iter
        
        iter=0
        xarr=0
        x=0
        y=0
        print*,'solar_r:',solar_r
        do while (iter<10)
            call get_hc(f(1),f(2),x,y,Rs,B0,solar_r)
            f=-(f-(/lat,lon/))
            print *,f,x,y,degrees(lat),degrees(lon)
            if (all(abs(f)<1.d-6)) exit
            call get_jac_hc(jac,x,y,Rs,B0,solar_r)
            r=pivoting_vec(jac,f)
            x=x+r(1)
            y=y+r(2)
            if (sqrt(x**2+y**2)>Rs) then
                x=x-r(1)/2.d0
                y=y-r(2)/2.d0
            end if
            iter=iter+1
        end do
    end subroutine
end module
    
        
