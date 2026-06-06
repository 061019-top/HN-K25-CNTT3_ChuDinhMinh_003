create database if not exists HotelBooking;
use HotelBooking;

-- PHẦN 1.1: THIẾT KẾ CSDL (10 ĐIỂM)
drop table if exists Room_Log;
drop table if exists Bookings;
drop table if exists Rooms;
drop table if exists Guest_Profiles;
drop table if exists Guests;

create table Guests (
    guest_id int primary key,
    full_name varchar(100) not null,
    email varchar(100) not null unique,
    phone varchar(15) not null unique,
    loyalty_points int default 0 check (loyalty_points >= 0)
);

create table Guest_Profiles (
    profile_id int primary key,
    guest_id int,
    address varchar(255) not null,
    birthday date not null,
    national_id varchar(20) not null unique,
    foreign key (guest_id) references Guests(guest_id) on delete cascade
);

create table Rooms (
    room_id int primary key,
    room_name varchar(50) not null,
    room_type varchar(20) not null check (room_type in ('Standard', 'Deluxe', 'Suite')),
    price_per_night decimal(15,2) not null check (price_per_night > 0),
    room_status varchar(20) not null check (room_status in ('Available', 'Occupied', 'Maintenance'))
);

create table Bookings (
    booking_id int primary key,
    guest_id int,
    room_id int,
    check_in_date datetime not null,
    check_out_date datetime not null,
    total_charge decimal(15,2) not null check (total_charge > 0),
    booking_status varchar(20) not null check (booking_status in ('Pending', 'Completed', 'Cancelled')),
    constraint chk_dates check (check_out_date > check_in_date),
    foreign key (guest_id) references Guests(guest_id),
    foreign key (room_id) references Rooms(room_id)
);

create table Room_Log (
    log_id int primary key,
    room_id int,
    action_type varchar(20) not null check (action_type in ('Check-in', 'Check-out', 'Maintenance', 'Cancelled')),
    change_note varchar(255) not null,
    logged_at datetime default current_timestamp,
    foreign key (room_id) references Rooms(room_id)
);

-- PHẦN 1.2: CHÈN DỮ LIỆU (15 ĐIỂM)
insert into Guests (guest_id, full_name, email, phone, loyalty_points) values
(1, 'Nguyen Van A', 'anv@gmail.com', '901234567', 150),
(2, 'Tran Thi B', 'btt@gmail.com', '912345678', 500),
(3, 'Le Van C', 'cle@yahoo.com', '922334455', 0),
(4, 'Pham Minh D', 'dpham@hotmail.com', '933445566', 1000),
(5, 'Hoang Anh E', 'ehoang@gmail.com', '944556677', 20);

insert into Guest_Profiles (profile_id, guest_id, address, birthday, national_id) values
(101, 1, '123 Le Loi, Q1, HCM', '1990/5/15', '12345'),
(102, 2, '456 Nguyen Hue, Q1, HCM', '1985/10/20', '23456'),
(103, 3, '789 Phan Chu Trinh, Da Nang', '1995/12/1', '34567'),
(104, 4, '101 Hoang Hoa Tham, Ha Noi', '1988/3/25', '45678'),
(105, 5, '202 Tran Hung Dao, Can Tho', '2000/7/10', '56789');

insert into Rooms (room_id, room_name, room_type, price_per_night, room_status) values
(1, 'Room 101', 'Standard', 100000, 'Available'),
(2, 'Room 202', 'Deluxe', 5000000, 'Occupied'),
(3, 'Room 303', 'Suite', 300000, 'Available'),
(4, 'Room 104', 'Standard', 200000, 'Occupied'),
(5, 'Room 205', 'Deluxe', 2000000, 'Maintenance');

insert into Bookings (booking_id, guest_id, check_in_date, check_out_date, total_charge, booking_status, room_id) values
(1001, 1, '2023/11/1 5 10:30', '2023 /11/18 12:00', 300000, 'Completed', 1),
(1002, 2, '2023/12/1    14:20', '2023/12/4 12:00', 20000000, 'Completed', 2),
(1003, 1, '2021/1/10  9:15', '2021/1/11 12:00', 5000000, 'Pending', 2),
(1004, 3, '2023/5/20  16:45', '2023/5/22 12:00', 900000, 'Cancelled', 3),
(1005, 4, '2024/1/18 11:00', '2024/1/20 12:00', 8000000, 'Completed', 4);

insert into Room_Log (log_id, room_id, action_type, change_note, logged_at) values
(1, 1, 'Check-in', 'Guest checked in', '2023/10/1 8:00'),
(2, 1, 'Check-out', 'Guest checked out', '2023/11/15 10:35'),
(3, 4, 'Maintenance', 'Room reported as damaged', '2023/11/20 15:00'),
(4, 2, 'Check-in', 'New guest arrival', '2023/11/25 9:00'),
(5, 3, 'Maintenance', 'Schedule maintenance', '2023/12/1 13:00');

-- Viết câu lệnh UPDATE cộng 200 điểm tích lũy cho các khách hàng có email là đuôi '@gmail.com'
update Guests 
set loyalty_points = loyalty_points + 200 
where email like '%@gmail.com';

-- Viết câu lệnh DELETE xóa các bản ghi trong Room_Log có logged_at trước ngày 10/11/2023.
delete from Room_Log 
where logged_at < '2023-11-10 00:00:00';

-- PHẦN 2: TRUY VẤN DỮ LIỆU CƠ BẢN (15 ĐIỂM)

-- Câu 1 (5đ): Lấy danh sách phòng (room_name, price_per_night, room_status) có giá thuê > 1.000.000 hoặc room_status = 'Maintenance' hoặc room_type = 'Suite'.
select room_name, price_per_night, room_status 
from Rooms 
where price_per_night > 1000000 
   or room_status = 'Maintenance' 
   or room_type = 'Suite';

-- Câu 2 (5đ): Lấy thông tin khách (full_name, email) có email thuộc domain '@gmail.com' và loyalty_points nằm trong khoảng từ 50 đến 300.
select full_name, email 
from Guests 
where email like '%@gmail.com' 
  and loyalty_points between 50 and 300;

-- Câu 3 (5đ): Hiển thị 3 booking có total_charge cao nhất, sắp xếp giảm dần, và bỏ qua booking cao nhất (chỉ lấy từ booking thứ 2 → thứ 4). Yêu cầu dùng LIMIT + OFFSET
select * from Bookings 
order by total_charge desc 
limit 3 offset 1;

-- PHẦN 3: TRUY VẤN DỮ LIỆU NÂNG CAO (20 ĐIỂM)
-- Câu 1 (6đ): Viết câu lệnh truy vấn lấy ra các thông tin lịch đặt phòng gồm : full_name, national_id, booking_id, check_in_date, total_charge
select 
    g.full_name, 
    gp.national_id, 
    b.booking_id, 
    b.check_in_date, 
    b.total_charge
from Bookings b
inner join Guests g on b.guest_id = g.guest_id
inner join Guest_Profiles gp on g.guest_id = gp.guest_id;

-- Câu 2 (7đ): Tính tổng số tiền thanh toán của mỗi khách. Chỉ hiển thị các khách có tổng chi tiêu của booking đã hoàn thành > 20.000.000 VNĐ.
select 
    g.guest_id,
    g.full_name, 
    sum(b.total_charge) as total_payment
from Guests g
inner join Bookings b on g.guest_id = b.guest_id
where b.booking_status = 'Completed'
group by g.guest_id, g.full_name
having sum(b.total_charge) > 20000000;

-- Câu 3 (7đ): Tìm thông tin phòng có price_per_night cao nhất trong danh sách các phòng đã từng xuất hiện trong booking thành công.
select r.* from Rooms r
inner join Bookings b on r.room_id = b.room_id
where b.booking_status = 'Completed'
order by r.price_per_night desc
limit 1;

-- PHẦN 4: INDEX VÀ VIEW (10 ĐIỂM)

-- Câu 1 (5đ): Tạo Composite Index tên idx_booking_status_cgh trên bảng Bookings gồm 2 cột: booking_status, check_in_date
create index idx_booking_status_cgh 
on Bookings (booking_status, check_in_date);

-- Câu 2 (5đ): Tạo View vw_guest_booking_stats hiển thị: Guest Name, Tổng số booking đã đặt, Tổng số tiền đã thanh toán (chỉ lấy booking không bị hủy)
create or replace view vw_guest_booking_stats as
select 
    g.full_name as 'Guest Name', 
    count(b.booking_id) as 'Total Bookings', 
    sum(b.total_charge) as 'Total Paid'
from Guests g
inner join Bookings b on g.guest_id = b.guest_id
where b.booking_status != 'Cancelled'
group by g.guest_id, g.full_name;

-- PHẦN 5: TRIGGER (10 ĐIỂM)

-- Câu 1 (5đ): Tạo trigger trg_after_update_booking_status. Khi một booking chuyển trạng thái sang 'Completed', tự động ghi vào Room_Log: action_type = 'Check-out', change_note = 'Booking Completed', room_id lấy từ booking liên quan, logged_at = NOW()
delimiter //
create trigger trg_after_update_booking_status
after update on Bookings
for each row
begin
    if new.booking_status = 'Completed' and old.booking_status != 'Completed' then
        insert into Room_Log (room_id, action_type, change_note, logged_at)
        values (new.room_id, 'Check-out', 'Booking Completed', current_timestamp);
    end if;
end //
delimiter ;

