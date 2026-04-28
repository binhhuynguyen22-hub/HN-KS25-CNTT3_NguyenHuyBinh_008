create database ktraDGNL;

use ktraDGNL;

create table ParkingSlots(
	slot_id varchar(5) PRIMARY key,
    floor int not null,
    slot_type VARCHAR(20) not null,
    is_occupied boolean not null 
);

create table Vehicles(
	vehicle_id varchar(10) primary key,
    vehicle_type varchar(20) not null,
    owner_name varchar(100),
    color varchar(20) not null
);

create table Tickets(
	ticket_id int primary key AUTO_INCREMENT,
    vehicle_id varchar(10) not null,
    ticket_type varchar(20) not null,
    issue_date date not null,
    FOREIGN KEY (vehicle_id) REFERENCES Vehicles(vehicle_id)
);

create table ParkingLogs (
	log_id int PRIMARY key AUTO_INCREMENT,
    ticket_id int,
    slot_id varchar(20),
    check_in_time datetime,
    check_out_time datetime,
    fee decimal(10,2),
    FOREIGN KEY (ticket_id) REFERENCES Tickets(ticket_id),
    FOREIGN KEY(slot_id) REFERENCES ParkingSlots(slot_id)
);

insert into ParkingSlots
values
('S01',1,'car',1),
('S02',1,'car',0),
('S03',2,'motorbike',1),
('S04',2,'motorbike',1),
('S05',1,'car',0);

insert into Vehicles
values
('29A-12345','car','Nguyễn Văn An','Black'),
('30H-67890','car','Trần Thị Bình','White'),
('29F-11122','motorbike','Lê Văn Cường','Blue'),
('29K-55566','motorbike','Phạm Minh Dũng','Red');

insert into Tickets
values
(1, '29A-12345', 'Monthly', '2025-01-01'),
(2, '30H-67890', 'Daily', '2025-11-10'),
(3, '29F-11122', 'Daily', '2025-11-10'),
(4, '29K-55566', 'Monthly', '2025-02-15');

insert into ParkingLogs
values
(1, 1, 'S01', '2025-11-10 08:00:00', '2025-11-10 12:00:00', 40000.00),
(2, 2, 'S02', '2025-11-10 09:00:00', NULL, NULL),
(3, 3, 'S03', '2025-11-10 10:00:00', '2025-11-10 18:00:00', 16000.00),
(4, 4, 'S04', '2025-11-11 07:00:00', NULL, NULL);

-- Xe tại log_id = 2 đã ra vào lúc '2025-11-10 15:00:00', tính phí 60,000 và cập nhật check_out_time, fee.
update ParkingLogs
set check_out_time = '2025-11-10 15:00:00',
fee = 60000
where log_id = 2;

-- Cập nhật is_occupied = 0 cho vị trí S01 vì xe đã rời bãi.
update ParkingSlots
set is_occupied = 0
where slot_id = 'S01';

-- Xóa tất cả các thông tin xe (Vehicles) không có thẻ gửi xe (Tickets) nào.
delete from Vehicles
where vehicle_id not in (
	select vehicle_id 
    from Tickets
);

-- Thêm ràng buộc cho cột floor: tầng gửi xe phải >= 1.
alter table ParkingSlots
ADD CONSTRAINT chk_floor Check(floor>= 1);

-- Thiết lập giá trị mặc định cho cột ticket_type là 'Daily'.
alter table Tickets
alter COLUMN ticket_type 
set DEFAULT 'Daily';

-- Thêm cột last_maintenance (DATE) vào bảng ParkingSlots để ghi nhận ngày bảo trì vị trí đỗ.
alter table ParkingSlots 
add column last_maintenance date;

-- truy van du lieu co ban
-- Liệt kê tất cả các vị trí đỗ xe còn trống (is_occupied = 0) ở tầng 1.
select *
from ParkingSlots
where is_occupied = 0 and floor = 1;

-- Lấy biển số xe và loại xe của tất cả các xe là 'Motorbike'.
select 
	vehicle_id,
    vehicle_type
from Vehicles
where vehicle_type = 'motorbike';

-- Hiển thị danh sách nhật ký vào/ra gồm log_id, check_in_time, sắp xếp theo check_in_time mới nhất.
select *
from ParkingLogs
ORDER BY check_in_time desc;

-- Lấy ra 3 vị trí đỗ xe có số tầng (floor) cao nhất.
select *
from ParkingSlots
ORDER BY floor desc limit 3;

-- Hiển thị thông tin xe (biển số, màu sắc), bỏ qua xe đầu tiên và lấy 2 xe tiếp theo.
select 
	vehicle_id,
    color
from Vehicles 
limit 2 offset 1;

-- Cập nhật fee bằng 0 cho tất cả các xe có ticket_type là 'Monthly' (xe tháng không thu phí lượt).
update ParkingLogs
set fee =0
where ticket_id in (
	select ticket_id 
    from Tickets 
    where ticket_type = 'Monthly'
);

-- Chuyển đổi toàn bộ owner_name của khách hàng thành chữ in hoa.
update Vehicles 
set owner_name = upper(owner_name);

-- Xóa các vị trí đỗ xe loại 'Motorbike' ở tầng 1 (nếu có) và xử lý ràng buộc khóa ngoại.
delete from ParkingSlots
where slot_type = 'motorbike' and floor =1;

-- truy van du lieu nang cao
-- Hiển thị log_id, vehicle_id, slot_id, check_in_time của những xe đang ở trong bãi (check_out_time IS NULL).
select
	pl.log_id,
    t.vehicle_id,
    pl.slot_id,
    pl.check_in_time
from ParkingLogs pl
inner join Tickets t on pl.ticket_id = t.ticket_id
where pl.check_out_time is null;

-- Tìm các lượt gửi xe có phí (fee) cao hơn mức phí trung bình của tất cả các lượt gửi đã thanh toán.
select *
from ParkingLogs
where fee > (
		select avg(fee) 
        from ParkingLogs
where fee is not null);

-- Tính tổng phí gửi xe dựa trên quy tắc: Nếu là xe 'Car' thì 10,000/giờ, xe 'Motorbike' thì 2,000/giờ. (Tiền = Số giờ * Đơn giá).



