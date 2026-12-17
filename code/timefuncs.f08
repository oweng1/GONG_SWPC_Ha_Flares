!written by Owen Giersch
!Module is supplied as is without any guarantee

module timefuncs
    use, intrinsic :: iso_fortran_env, only : stdout=>output_unit,stderr=>error_unit    !set variables for stdout, stderr
    implicit none
    
    !this module contains the time data type and subroutines and functions for processing and handling times
    private     !private variables, functions and subroutines
    
    !abbrieviation for month names
    character(len=3),parameter,dimension(1:12) :: mabr=(/ "JAN", &
                                                          "FEB", &
                                                          "MAR", &
                                                          "APR", &
                                                          "MAY", &
                                                          "JUN", &
                                                          "JUL", &
                                                          "AUG", &
                                                          "SEP", &
                                                          "OCT", &
                                                          "NOV", &
                                                          "DEC" /)
       
    !Full month names
    character(len=9),parameter,dimension(1:12) :: mname=(/ "JANUARY  ", &
                                                           "FEBRUARY ", &
                                                           "MARCH    ", &
                                                           "APRIL    ", &
                                                           "MAY      ", &
                                                           "JUNE     ", &
                                                           "JULY     ", &
                                                           "AUGUST   ", &
                                                           "SEPTEMBER", &
                                                           "OCTOBER  ", &
                                                           "NOVEMBER ", &
                                                           "DECEMBER " /)
    
    !the time data type
    type :: time
        double precision :: jd  !jd is the julian day
        
    contains
        !procedures for time type 
        procedure :: j2000=>get_j2000, &                                !return the j2000 value
                     mjd=>get_mjd, &                                    !return the mjd value
                     unix=>get_unix, &                                  !return the unix time
                     values=>get_tmvalues, &                            !return the year, month, day, hour, minute, seconf, millisecond as and array
                     iso=>get_iso, &                                    !return the iso format
                     to_str=>time_to_fmt, &                             !return in a specified format
                     floor=>time_floor, &                               !round to start of ut day
                     ceiling=>time_ceiling, &                           !round to next ut day
                     daysinmonth                                        !number of days in the current month
    end type
    
    interface time
        !the time constructor
        module procedure time_constructor
    end interface
    
    interface operator (+)
        !plus operator for both double precision number first and time object first
        module procedure :: time_plus_dble,dble_plus_time
    end interface
    
    interface operator (-)
        !minus operators
        module procedure :: time_minus_dble, &                          !computes a new time by subtracting a number of days from a supplied time
                            time_minus_time                             !computes the difference in days between 2 times
    end interface
    
    interface operator (>)
        !greater than operator for two times
        module procedure time_greater_than
    end interface
    
    interface operator (>=)
        !greater than or equal to operator for two times
        module procedure time_greaterequal_than
    end interface
    
    interface operator (<)
        !less than operator for two times
        module procedure time_less_than
    end interface
    
    interface operator (<=)
        !less than or equal to operator for two times
        module procedure time_lessequal_than
    end interface
    
    interface operator (==)
        !equal to operator for two times 
        module procedure time_equal_to
    end interface
    
    interface operator (/=)
        !not equal to operator for two times 
        module procedure time_notequal_to
    end interface
    
    !public precedures
    public :: time,time_constructor,operator(+),operator(-),operator(>),operator(>=),operator(<), operator(<=),operator(==), &
        operator(/=),monthindex2name,monthname2index,monthabr2index,monthindex2abr,now,time_diff,wall_time
    
    !Valid format specifiers:
    !   %Y - 4 digit year (5 digit for negative years)
    !   %m - digit month
    !   %b - 3 character month abrievation
    !   %B - full month name
    !   %d - 2 digit day
    !   %H - 2 digit hour
    !   %M - 2 digit minute
    !   %S - 2 digit second
    !   %f - 3 digit millisconds
    !   %% - literal % character
    !  All other characters are literals
    
contains
    function monthindex2name(i) result(r)
        !converts a month index (1 - 12) to itss corresponding name
        
        integer,intent(in) :: i                                         !supplied month index as argument to function  
        
        character(len=:),allocatable :: r                               !returned month name
        
        if (i<1 .or. i> 12) then                                        !if i outside of valid range
            r=""                                                        !set r to empty string
        else                                                            !otherwise
            r=trim(mname(i))                                            !set r to the approiate name
        end if
    end function
    
    function monthname2index(m) result(r)
        ! converts a month name to its corresponding index
        
        character(len=*),intent(in) :: m                                !supplied month name as argument to function
        character(len=:),allocatable :: mn                              !capitalized month name
        integer :: r                                                    !returned month index
        integer :: i                                                    !counting variable
        integer :: asc                                                  !accii value of character in month name
        
        r=0                                                             !set r to zero
        
        allocate(character(len=len_trim(m)) :: mn)                      !set mn to size of m
        do i=1,len_trim(m)                                              !go through each character in m
            asc=ichar(m(i:i))                                           !get ascii value of ith character in m
            if (asc>96 .and. asc<123) then                              !if ith character is lowercase
                mn(i:i)=achar(asc-32)                                   !set ith character in mn to uppercase version of ith character in m
            else                                                        !otherwise
                mn(i:i)=m(i:i)                                          !set ith character in mn to ith character in m
            end if
        end do
        
        do i=1,12                                                       !go through each month
            if (mn==trim(mname(i))) then                                !if mn matches ith month name
                r=i                                                     !set r to i
                exit                                                    !exit do loop
            end if
        end do
    end function
    
    function monthindex2abr(i) result(r)
        !returns month abbrieviation from a supplied month index (1 -12)
        
        integer,intent(in) :: i                                         !the supplied month index
        
        character(len=:),allocatable :: r                               !the returned month abbrieviation
        
        if (i<1 .or. i> 12) then                                        !if i outside range 1 to 12
            r=""                                                        !set r to empty string
        else                                                            !otherwise
            r=mabr(i)                                                   !set r to the appropriate month abbrievation.
        end if
    end function
    
    function monthabr2index(m) result(r)
        !gets the month index from a supplied month abbrieviation
    
        character(len=*),intent(in) :: m                                !supplied month name as abbrieviation to function
        character(len=:),allocatable :: mn                              !capitalized month abbrieviation
        integer :: r                                                    !returned month index
        integer :: i                                                    !counting variable
        integer :: asc                                                  !accii value of character in month abbrieviation
                                                                        
        r=0                                                             !set r to zero
                                                                        
        allocate(character(len=len_trim(m)) :: mn)                      !set mn to size of m
        do i=1,len_trim(m)                                              !go through each character in m
            asc=ichar(m(i:i))                                           !get ascii value of ith character in m
            if (asc>96 .and. asc<123) then                              !if ith character is lowercase
                mn(i:i)=achar(asc-32)                                   !set ith character in mn to uppercase version of ith character in m
            else                                                        !otherwise
                mn(i:i)=m(i:i)                                          !set ith character in mn to ith character in m
            end if
        end do
        
        do i=1,12                                                       !go through each month
            if (mn==trim(mabr(i))) then                                 !if mn matches ith month abbrieviation
                r=i                                                     !set r to i
                exit                                                    !exit do loop
            end if
        end do
    end function

    function time_constructor(jd,j2000,mjd,unix_int,unix_dble,iso,values,str,format) result(r)
        !This function calculates the time in different formats from a given time parameter.
        !If multiple parameters are supplied then only the first is used.
        
        implicit none
        
        double precision,intent(in),optional :: jd                      !Optional import variable for Julian Day
        double precision,intent(in),optional :: j2000                   !Optional import variable for J2000 representation
        double precision,intent(in),optional :: mjd                     !Optional import variable for Modified Julian Day
        integer(kind=8),intent(in),optional :: unix_int                 !Optional import variable for unix time represented as an integer (to nearest second)
        double precision,intent(in),optional :: unix_dble               !Optional import variable for unix time represented as a double precision (allows for fraction of a second)
        character(len=*),intent(in),optional :: iso                     !Optional import variable for ISO or ISOT format of time (character between date and time is ignored)
        integer,intent(in),dimension(:),optional :: values              !Optional import variable for time values. It must be an integer of array of at least year, month, day (y,m,d,h,ms,hundredths of a second)
        character(len=*),optional :: str                                !Optional import variable for string representaion of times. Format must be supplied.
        character(len=*),optional :: format                             !Format of the supplied string
        
        type(time) :: r                                                 !return time type
        
        if (present(jd)) then                                           !if jd is supplied
            r%jd=jd                                                     !if set r%jd to jd
        elseif (present(j2000)) then                                    !else if j2000 is present
            r%jd=from_j2000(j2000)                                      !convert j2000 to jd
        elseif (present(mjd)) then                                      !else if mjd is present
            r%jd=from_mjd(mjd)                                          !convert mjd to jd
        elseif (present(unix_int)) then                                 !else if unix_int is present
            r%jd=from_unix_int(unix_int)                                !convert unix_int to jd
        elseif (present(unix_dble)) then                                !else if unix_dble is present
            r%jd=from_unix_dble(unix_dble)                              !convert unix_dble to jd
        elseif (present(values)) then                                   !else if values is present
            r%jd=from_values(values)                                    !convert values to jd
        elseif (present(iso)) then                                      !else if iso is present
            r%jd=from_iso(iso)                                          !convert iso to jd
        elseif (present(str)) then                                      !else if str is present
            r%jd=from_format(str,format)                                !convert str to jd using supplied format
        end if
    end function
    
    function from_j2000(j2000) result(jd)
        !converts a j2000 time to julian day
        
        double precision,intent(in) :: j2000                            !supplied j2000 time
        double precision :: jd                                          !returned julian day time
        
        jd=j2000+2451545.0d0                                            !convert j2000 to julian day
    end function
    
    function from_mjd(mjd) result(jd)
        !converts a modified julian day to julian day
        
        double precision,intent(in) :: mjd                              !supplied modified julian day
        double precision :: jd                                          !returned julian day time
        
        jd=mjd+2400000.5d0                                              !convert modified julian day to julian day
    end function
    
    function from_unix_int(unix) result(jd)
        !convert a unix time represented as an integer to julian day
        integer(kind=8),intent(in) :: unix                              !supplied integer unix time
        double precision :: jd                                          !returned julian day time
                                                                        
        jd=(dble(unix)/86400.d0)+2440587.5                              !convert integer unix time to julian day
    end function
    
    function from_unix_dble(unix) result(jd)
        !convert a unix time represented as a double precision to julian day
        
        double precision,intent(in) :: unix                             !supplied double precision unix time
        double precision :: jd                                          !returned julian day time
                                                                        
        jd=(unix/86400.d0)+2440587.5                                    !convert double precision unix time to julian day
    end function
    
    function from_values(v) result(jd)
        !calculates a julian day from an array of 7 integers 
        
        integer,intent(in),dimension(:) :: v                            !supplied array of integers (y,m,d,h,ms,hundredths of a second)
        double precision :: jd                                          !returned julian day time
        
        !Local Variables:
        integer :: nv                                                   !number of values supplied
        integer,dimension(1:7) :: values                                !list of values
        
        double precision :: y1                                          !corrected number of years
        double precision :: mo1                                         !corrected number of months
        double precision :: a                                           !number of centuries
        double precision :: b                                           !number of leap years
        
        nv=size(v)                                                      !get number of supplied values
        if (nv<3 .or. nv>7) then                                        !must be at least 3 values and no more than 7
            write(stderr,'("Invalid number of values passed to time: ",I2)') nv     !write error message
            call exit(1)                                                !exit with error value 1
        end if
        
        values=0                                                        !set values to zero
        values(1:nv)=v                                                  !set the first nv values to those supplied
        
        !set up the months and years
        y1=dble(values(1))
        mo1=dble(values(2))
        if (mo1<3.d0) then  
            y1=y1-1.d0
            mo1=mo1+12.d0
        end if
	
        a=dble(floor(y1/100.d0))    !calculate a
        b=2.d0-a+dble(floor(a/4.d0))    !calculate b
        !calculate number of julian days
        jd=dble(floor(365.25d0*(y1+4716.d0))+floor(30.6001d0*(mo1+1.d0))+dble(values(3))+b-1524.5d0)
        jd=jd+(dble(values(4))*3600.d0+dble(values(5))*60.d0+dble(values(6)))/86400.d0+dble(values(7))/86400000.d0    !add on fraction of a day
    end function
    
    function from_iso(iso) result(jd)
        !convert an iso or isot time format to julian day
        
        character(len=*),intent(in) :: iso                              !supplied iso or isot time
        double precision :: jd                                          !returned julian day time
        
        integer,dimension(1:7) :: v                                     !year, month, day,hour, minute, second, thousandths of a second
        integer :: i,n                                                  !counting variable, number of characters in iso string
        character(len=:),allocatable :: str                             !trimmed iso string
        integer :: j                                                    !single digit in iso string
        
        v=0                                                             !set all elements in v to zero
        str=trim(iso)                                                   !trim the ios string and store in iso
        n=len(str)                                                      !get length of string
        
        read(str(1:10),fmt='(I4,2(TR1,I2))') (v(i),i=1,3)               !get year month, day
        if (n>=13) read(str(12:13),fmt='(I2)') v(4)                     !get hour if present
        if (n>=16) read(str(15:16),fmt='(I2)') v(5)                     !get minute if present
        if (n>=19) read(str(18:19),fmt='(I2)') v(6)                     !get second if present
        if (n>=21) then                                                 !if more than 20 characters
            if (str(20:20)=='.') then                                   !if the 20th character is a decimal point
                do i=21,n                                               !go through characters 21 to n             
                    write(str(i:i),'(I1)') j                            !get the ith character in iso string
                    v(7)=v(7)+j*10**(23-i)                              !add to v(7) multiplied by appropriate power of 10
                end do
            end if
        end if
        
        jd=from_values(v)                                               !get the julian day
    end function
    
    function monthidxfromfmtstr(str,p) result(r)
        !gets the month name from a supplied string and the starting position. month index is returned in r
        
        character(len=*),intent(in) :: str                              !the string containing the time
        integer,intent(in) :: p                                         !starting position of the month
        
        integer :: r                                                    !the month index to return
        integer :: i                                                    !month index in loop
        integer :: mp                                                   !starting position of the month
        
        r=0                                                             !set r to zero
        do i=1,12                                                       !go through each month
            mp=index(str(p:len_trim(str)),trim(mname(i)))                 !get position of month name in string starting from p
            if (mp==1) then                                             !if mp is 1
                if (mp==p) r=i                                          !set r to i
                exit                                                    !exit loop
            end if
        end do
    end function
    
    function from_format(str,fmt) result(jd)
        !converts a string to a julian day given format specifiers
        
        character(len=*),intent(in) :: str,fmt                          !the string and time format
        double precision :: jd                                          !the julian day
        
        character(len=:),allocatable :: s                               !uppercase version of str
        character(len=:),allocatable :: f                               !trimmed version of fmt
        integer,dimension(1:7) :: v                                     !the values stored in a 7 element integer array
        integer :: ns                                                   !number of characters in s 
        integer :: nf                                                   !number of characters in f
        integer :: i                                                    !position in the f string
        integer :: p                                                    !position in the s string
        logical :: percent                                              !true if % character found if f string
        character :: c                                                  !character in f string
        integer :: asc                                                  !ascii value of character in s string
        
        v=0                                                             !set all elements in v to zero
        
        !convert all lower case characters in str to uppercase and store in s
        allocate(character(len=len_trim(str)) :: s)                     
        do i=1,len_trim(str)
            asc=ichar(s(i:i))
            if (asc>96 .and. asc<123) s(i:i)=achar(asc-32)
        end do
        
        f=trim(fmt)                                                     !trim fmt and set to f
        ns=len(s)                                                       !number of characters in s
        nf=len(f)                                                       !number of characters in f
        
        p=1                                                             !set p (position in s string) to 1
        percent=.false.                                                 !set percent to false
        do i=1,nf                                                       !go through each character in format string
            c=f(i:i)                                                    !get ith character in format string 
            if (percent) then                                           !if percent is true
                percent=.false.                                         !set percent to false
                if (c=='d') then                                        !if c is d
                    read(s(p:p+1),'(I2)') v(3)                          !set the day value
                    p=p+2                                               !increment p by 2
                elseif (c=='m') then                                    !if c is m
                    read(s(p:p+1),'(I2)') v(2)                          !set the month value
                    p=p+2                                               !increment p by 2
                elseif (c=='H') then                                    !if c is H
                    read(s(p:p+1),'(I2)') v(4)                          !set the hour value
                    p=p+2                                               !increment p by 2
                elseif (c=='M') then                                    !if c is M
                    read(s(p:p+1),'(I2)') v(5)                          !set the minute value
                    p=p+2                                               !increment p by 2
                elseif (c=='S') then                                    !if c is S
                    read(s(p:p+1),'(I2)') v(6)                          !set the second value
                    p=p+2                                               !increment p by 2
                elseif (c=='Y') then                                    !if c is Y
                    if (s(p:p)=='+' .or. s(p:p)=='-') then              !if year has plus or minus
                        read(s(p:p+4),'(I5)') v(1)                      !set year using 5 characters
                        p=p+5                                           !increment p by 5
                    else                                                !otherwise                                
                        read(s(p:p+3),'(I4)') v(1)                      !set year using 4 characters
                        p=p+4                                           !increment p by 4
                    end if
                elseif (c=='f') then                                    !if c is f
                    read(s(p:p+2),'(I3)') v(7)                          !set thousandths of a second
                    p=p+3                                               !increment p by 3
                elseif (c=='b') then                                    !if c is b (a month abbrieviation)
                    v(2)=monthabr2index(s(p:p+2))                       !set the month value
                    p=p+3                                               !increment p by 3
                elseif (c=='B') then                                    !if c is B
                    v(2)=monthidxfromfmtstr(s,p)                        !get the month index
                    p=p+len_trim(mname(v(2)))                           !increment p by length of the month name
                elseif (c=='%') then                                    !if c is percent
                    if (s(p:p)=='%') then                               !if s at position p is percent
                        p=p+1                                           !increment p
                    else                                                !otherwise
                        exit                                            !exit the loop
                    end if
                end if
            else                                                        !if percent is false
                if (c=='%') then                                        !if c is percent
                    percent=.true.                                      !set percent to true
                else                                                    !otherwise
                    if (s(p:p)==c) then                                 !if pth character in s equals c
                        p=p+1                                           !increment p
                    else                                                !otherwise exit
                        exit
                    end if
                end if
            end if
        end do
        jd=from_values(v)                                               !compute the julian day
    end function
    
    function get_j2000(this) result(r)
        !return the j2000 value
        
        class(time),intent(in) :: this                                  !time object argument
        double precision :: r                                           !j2000 value
        
        r=this%jd-2451545.0d0                                           !compute j2000
    end function
    
    function get_mjd(this) result(r)
        !returns the modified julian day
        
        class(time),intent(in) :: this                                  !time object argument
        double precision :: r                                           !mjd value
        
        r=this%jd-2400000.5d0                                           !compute mjd
    end function
    
    function get_unix(this) result(r)
        !returns the modified julian day
        
        class(time),intent(in) :: this                                  !time object argument
        integer(kind=8) :: r                                            !returns the unix time as an 8 byte integer
        
        r=nint((this%jd-2440587.5d0)*86400.d0,kind=8)                   !compute unix time
    end function
    
    function get_tmvalues(this) result(v)
        !returns the time values in a 7 element integer array julian day
        
        class(time),intent(in) :: this                                  !time object argument
        integer,dimension(1:7) :: v                                     !time values array
        
        double precision :: n1
        double precision :: z   !integer part of julian day
        double precision :: f   !fractional part of julian day
        
        double precision :: alph
        double precision :: a
        double precision :: b
        double precision :: c
        double precision :: d1
        double precision :: e
        integer :: t
        
        n1=this%jd+0.5d0
        z=dble(floor(n1))   !get number of days
        f=n1-z              !get fraction of a day
        alph=dble(floor((z-1867216.25d0)/36524.25d0))    !compute alpha
        a=z+1.d0+alph-dble(floor(alph/4.d0))    !compute a
        b=a+1524.d0         !compute b
        c=dble(floor((b-122.1d0)/365.25d0)) !compute c
        d1=dble(floor(365.25d0*c)) !compute d
        e=dble(floor((b-d1)/30.6001d0)) !compute e
		
        v(3)=int(b-d1-dble(int(30.6001d0*e)))  !calculate day of month
        
        !calculate month
        if (e<14.d0) then 
            v(2)=nint(e-1.d0)
        else 
            v(2)=nint(e-13.d0)
        end if
        
        !calculate year
        if (v(2)>2) then 
            v(1)=nint(c-4716.d0)
        else 
            v(1)=nint(c-4715.d0)
        end if
        
        t=nint(f*86400000.d0)
        v(7)=mod(t,1000)
        t=floor(dble(t)/1000.d0)
        v(6)=int(mod(t,60))
        t=floor(dble(t)/60.d0)
        v(5)=int(mod(dble(t),60.d0))
        v(4)=floor(dble(t)/60.d0)
    end function
    
    function get_iso(this) result(r)
        !returns the iso time string
        
        class(time),intent(in) :: this                                  !time object argument
        character(len=23) :: r                                          !return string
        integer,dimension(1:7) :: v                                     !integer array of 7 values for time (year, month, day, hor, minute, second, millisecond)
        
        v=this%values()                                                 !get the integer values
        !create the iso string
        write(r,fmt='(I4.4,5(A1,I2.2),A1,I3.3)') v(1),"-",v(2),"-",v(3)," ",v(4),":",v(5),":",v(6),".",v(7)
    end function
    
    function time_to_fmt(this,fmt) result(r)
        !returns the julian day
        
        class(time),intent(in) :: this                                  !time object argument
        character(len=*) :: fmt                                         !the string to format the output
        
        character(len=:),allocatable :: r                               !the time as a formatted string
        logical :: percent                                              !holds if a percent found
        integer :: i                                                    !counting variable
        character :: c                                                  !character at position i of the format
        integer,dimension(1:7) :: v                                     !the time values as an integer array (year,month,day,hour,minute,second,millsecond)
        character(len=20) :: str                                        
        
        v=this%values()                                                 !get the time values from this
        r=""                                                            !set r to empty string
        
        percent=.false.                                                 !set percent to false
        do i=1,len_trim(fmt)                                            !go through ecah character in fmt
            c=fmt(i:i)                                                  !get the character at ith position in fmt
            if (percent) then                                           !if percent is true
                percent=.false.                                         !set percent to false
                if (c=='d') then                                        !if c is d
                    write(str,'(I2.2)') v(3)                            !write day value to str
                elseif (c=='m') then                                    !otherwise if c is m
                    write(str,'(I2.2)') v(2)                            !write day value to str
                elseif (c=='H') then                                    !otherwise if h is H
                    write(str,'(I2.2)') v(4)                            !write hour value to str
                elseif (c=='M') then                                    !otherwise if c is M
                    write(str,'(I2.2)') v(5)                            !write minute value to str
                elseif (c=='S') then                                    !otherwise if c is S
                    write(str,'(I2.2)') v(6)                            !write second value to str
                elseif (c=='Y') then                                    !otherwise if c is Y
                    if (v(1)<0) then                                    !if year is less than 0 then
                        write(str,'(I5.5)') v(1)                        !write year as 5 character string (to account for minus sign)
                    else                                                !otherwise
                        write(str,'(I4.4)') v(1)                        !write year as 4 character string
                    end if
                elseif (c=='f') then                                    !if c is f
                    write(str,'(I3.3)') v(7)                            !write milliseconds value to str
                elseif (c=='b') then                                    !if c is b
                    write(str,'(A)') mabr(v(2))                         !write month abbrievation to str
                elseif (c=='B') then                                    !if c is B
                    write(str,'(A)') mname(v(2))                        !write month name to str
                elseif (c=='%') then                                    !if c is %
                    str='%'                                             !write % to str
                else                                                    !any other character
                    exit                                                !exit
                end if
                r=r // trim(str)                                        !append str to r
            else                                                        !otherwise
                if (c=='%') then                                        !if c is %
                    percent=.true.                                      !set % to true
                else                                                    !otherwise
                    r=r // c                                            !append c to r
                end if
            end if    
        end do
        
    end function

    function time_plus_dble(t,td) result(r)
        !function for plus operator where the return value is t (time object) + td (number of days)
        
        type(time),intent(in) :: t                                      !time object
        double precision,intent(in) :: td                               !number of days (can include fractional part) to add to time
        type(time) :: r                                                 !time object to return
        
        r=time(jd=t%jd+td)                                              !add number of days to time object
    end function
    
    function dble_plus_time(td,t) result(r)
        !function for plus operator where the return value is td (number of days) + t (time object)
        
        double precision,intent(in) :: td                               !number of days (can include fractional part) to add to time
        type(time),intent(in) :: t                                      !time object
        type(time) :: r                                                 !time object to return
                                                                        
        r=time(t%jd+td)                                                 !add number of days to time object
    end function
    
    function time_minus_dble(t,td) result(r)
        !function for minus operator where the return value is t (time object) - td (number of days)
        
        type(time),intent(in) :: t                                      !time object
        double precision,intent(in) :: td                               !number of days (can include fractional part) to subtract from time
        type(time) :: r                                                 !time object to return
                                                                        
        r=time(t%jd-td)                                                 !subtract number of days from time object
    end function
    
    function time_minus_time(t1,t2) result(r)
        !function for minus operator where the return value is t1 (time object) - t2 (time object)
        
        type(time),intent(in) :: t1,t2                                  !time objects to subtract
        double precision :: r                                           !double precision result of subtraction in days
                                                                        
        r=t1%jd-t2%jd                                                   !subtract t1 from t2
    end function
    
    function time_greater_than(t1,t2) result(r)
        !greater than operator for two times
        
        type(time),intent(in) :: t1,t2                                  !time objects to compare
        logical :: r                                                    !return result
        
        r=t1%jd>t2%jd                                                   !return result of t1 julian day > t2 julian day
    end function
    
    function time_greaterequal_than(t1,t2) result(r)
        !greater than or equal to operator for two times
        
        type(time),intent(in) :: t1,t2                                  !time objects to compare
        logical :: r                                                    !return result
                                                                        
        r=t1%jd>=t2%jd                                                  !return result of t1 julian day >= t2 julian day
    end function
    
    function time_less_than(t1,t2) result(r)
        !less than operator for two times
        
        type(time),intent(in) :: t1,t2                                  !time objects to compare
        logical :: r                                                    !return result
                                                                        
        r=t1%jd<t2%jd                                                   !return result of t1 julian day < t2 julian day
    end function
    
    function time_lessequal_than(t1,t2) result(r)
        !less than or equal to operator for two times
        
        type(time),intent(in) :: t1,t2                                  !time objects to compare
        logical :: r                                                    !return result
                                                                        
        r=t1%jd<=t2%jd                                                  !return result of t1 julian day <= t2 julian day
    end function
    
    function time_equal_to(t1,t2) result(r)
        !equal to operator for two times
        
        type(time),intent(in) :: t1,t2                                  !time objects to compare
        logical :: r                                                    !return result
                                                                        
        r=t1%jd==t2%jd                                                  !return result of t1 julian day == t2 julian day
    end function
    
    function time_notequal_to(t1,t2) result(r)
        !not equal to operator for two times
        
        type(time),intent(in) :: t1,t2                                  !time objects to compare
        logical :: r                                                    !return result
                                                                        
        r=t1%jd/=t2%jd                                                  !return result of t1 julian day /= t2 julian day
    end function
    
    function time_floor(this) result(r)
        !rounds time down to nearest UT day
        
        class(time),intent(in) :: this                                  !time object
        type(time) :: r                                                 !result to return
        
        r=time(mjd=dble(floor(this%mjd())))                             !round the time down to start of nearest UT day
    end function
    
    function time_ceiling(this) result(r)
        !rounds time up to nearest UT day
        
        class(time),intent(in) :: this                                  !time object
        type(time) :: r                                                 !result to return
                                                                        
        r=time(mjd=dble(ceiling(this%mjd())))                           !round the time up to start of nearest UT day
    end function
    
    function time_diff(t1,t2,unit) result(r)
        !function computes the difference between 2 times and returns 
        !the result as double precision number in terms of the unit
        !supplied
        
        !valid units are:
        !   'msec' - milliseconds
        !   'sec' - seconds
        !   'min' - minutes
        !   'hour' - hours
        !   any other value of unit or unit is omitted returns days
        
        type(time),intent(in) :: t1,t2                                  !times to subtract
        character(len=*),intent(in),optional :: unit                    !unit to return time difference in
        
        double precision :: r                                           !return result
        
        r=t1%jd-t2%jd                                                   !compute time difference in days
        if (present(unit)) then                                         !if unit is present
            select case(unit)
                case('msec')                                            !if unit is msec, convert difference to milliseconds
                    r=r*86400000.d0
                case('sec')                                             !if unit is sec, convert difference to seconds
                    r=r*86400.d0
                case('min')                                             !if unit is min, convert difference to  minutes
                    r=r*1440.d0
                case('hour')                                            !if unit is hour, convert difference to hours
                    r=r*24.d0
            end select
        end if
    end function
    
    function daysinmonth(this) result(r)
        !compute the number of days in the month for a supplied time
        
        class(time),intent(in) :: this                                  !the supplied time
        integer :: r                                                    !return result
        integer,dimension(1:7) :: v                                     !the time as an integer array (year,month,day,hour,minute,second,millisecond)
        
        v=this%values()                                                 !get the time values
        select case(v(2))                                               !select the month element of the time array
            case(1,3,5,7,8,10,12)                                       !set r to 31 for months with 31 days
                r=31
            case(4,6,9,11)                                              !set r to 31 for months with 31 days
                r=30
            case(2)                                                     !deal with february and leap years
                r=29
                if (mod(v(1),4)/=0) then
                    r=28
                else
                    if (mod(v(1),100)==0 .and. mod(v(1),400)/=0) r=28
                end if
        end select
    end function
    
    function now() result(r)
        !gets the current time
        
        type(time) :: r                                                 !the current time to return
        integer,dimension(1:8) :: v                                     !the system time stored in an array
        
        call date_and_time(values=v)                                    !get the current time
        r=time(values=(/ v(1),v(2),v(3),v(5),v(6),v(7) /))              !return as time object
    end function
    
    function wall_time() result(r)
        !gets the current wall time
        integer(kind=8) :: counts,count_rate,count_max                  !variables required to get the system time
        double precision :: r                                           !return result
        
        !get the sytem time values
        call system_clock(count=counts,count_rate=count_rate,count_max=count_max)
        r=dble(counts)/dble(count_rate)                                 !compute the time in seconds
    end function
    
end module
