drop database if exists logistics;
create database logistics;
use logistics;

-- PHẦN 1: THIẾT KẾ CSDL & CHÈN DỮ LIỆU
-- 1.1. Thiết kế bảng

-- Bảng 1 (Shippers)
create table shippers(
	driver_id int primary key auto_increment,
    full_name varchar(100) not null,
    phone_number varchar(15) unique not null,
    license_type varchar(5) not null,
    rating int check(rating between 0 and 5) default(5)
);

-- Bảng 2 (Vehicle_Details)
create table vehicle_details(
	vehicle_id int primary key auto_increment,
    driver_id int not null,
    license_plate varchar(15) not null unique,
    vehicle_type enum('Truck', 'Motorbike', 'Container'),
	max_payload int check(max_payload > 0) not null,
    foreign key (driver_id) references shippers(driver_id)
);

-- Bảng 3 (Shipments)
create table Shipments(
	shipment_id int primary key auto_increment,
    product_name varchar(100) not null,
    actual_weight int not null check(actual_weight > 0),
    shipment_value decimal(18,2) not null,
    shipment_status enum('In Transit', 'Delivered', 'Returned') not null
);

-- Bảng 4 (Delivery_Orders)
create table Delivery_Orders(
	order_id int primary key auto_increment,
    shipment_id int not null,
    driver_id int not null,
    vehicle_id int,
    assigned_time datetime default(current_timestamp()),
    shipping_fee decimal(18,2) not null,
    order_status enum('Pending', 'Processing', 'Finished', 'Cancelled') not null,
    foreign key (shipment_id) references Shipments(shipment_id),
    foreign key (driver_id) references shippers(driver_id),
    foreign key (vehicle_id) references vehicle_details(vehicle_id)
);

-- Bảng 5 (Delivery_Log)
create table Delivery_Log(
	log_id int primary key auto_increment,
    order_id int not null,
    current_location varchar(100) not null,
    log_time datetime default(current_timestamp()),
    note varchar(100) not null,
    foreign key (order_id) references Delivery_Orders(order_id)
);

-- 1.2 Thao tác dữ liệu DML
insert into Shippers values
(1, 'Nguyen Van An', '0901234567', 'C', 4.8),
(2, 'Tran Thi Binh', '0912345678', 'A2', 5),
(3, 'Le Hoang Nam', '0983456789', 'FC', 4.2),
(4, 'Pham Minh Duc', '0354567890', 'B2', 4.9),
(5, 'Hoang Quoc Viet', '0775678901', 'C', 4.7);

insert into Vehicle_Details values
(101, 1, '29C-123.45', 'Truck', 3500),
(102, 2, '59A-888.88', 'Motorbike', 500),
(103, 3, '15R-999.99', 'Container', 32000),
(104, 4, '30F-111.22', 'Truck', 1500),
(105, 5, '43C-444.55', 'Truck', 5000);

insert into Shipments values 
(5001, 'Smart TV Samsung 55 inch', 25.5, 15000000, 'In Transit'),
(5002, 'Laptop Dell XPS', 2.0, 35000000, 'Delivered'),
(5003, 'Máy nén khí công nghiệp', 450.0, 120000000, 'In Transit'),
(5004, 'Thùng trái cây nhập khẩu', 115.0, 2500000, 'Returned'),
(5005, 'Máy giặt LG Inverter', 70.0, 9500000, 'In Transit');

insert into Delivery_Orders values 
(9001, 5001, 1, 101, '2024-05-20 08:00:00', 2000000, 'Processing'),
(9002, 5002, 2, 102, '2024-05-20 09:30:00', 3500000, 'Finished'),
(9003, 5003, 3, 103, '2024-05-20 10:15:00', 2500000, 'Processing'),
(9004, 5004, 4, 105, '2024-05-21 07:00:00', 1500000, 'Finished'),
(9005, 5005, 5, 104, '2024-05-21 08:45:00', 2500000, 'Pending');

insert into Delivery_Log values 
(1, 9001, 'Kho tổng (Hà Nội)', '2024-05-20 08:15:00', 'Rời kho'),
(2, 9001, 'Trạm thu phí Phủ Lý', '2024-05-20 10:00:00', 'Đang giao'),
(3, 9002, 'Quận 1, TP.HCM', '2024-05-20 10:30:00', 'Đã đến điểm đích'),
(4, 9003, 'Cảng Hải Phòng', '2024-05-21 11:00:00', 'Rời kho'),
(5, 9004, 'Kho hoàn hàng (Đà Nẵng)', '2024-05-21 14:00:00', 'Đã nhập kho trả hàng');

-- YEU CAU THAO TAC DU LIEU 
-- Tăng phí vận chuyển thêm 10% cho tất cả phiếu điều phối:
-- có trạng thái 'Finished'
-- và có trọng lượng hàng hóa lớn hơn 100kg
set sql_safe_updates = 0;

update Delivery_Orders
set shipping_fee = shipping_fee * 1.1
where order_status = 'Finished' 
  and  shipment_id in (select shipment_id
                       from shipments
                       where actual_weight > 100);
                       
-- Xóa các bản ghi trong Delivery_Log có thời điểm ghi nhận trước ngày: 2024-05-21
delete from Delivery_Log
where log_time < '2024-05-21 00:00:00';

-- PHẦN 2: TRUY VẤN DỮ LIỆU CƠ BẢN

-- Câu 1 (5đ): 
-- Liệt kê:
-- Biển số xe.
-- Loại xe.
-- Tải trọng tối đa.
--      	của các phương tiện:
-- có trọng tải lớn hơn 5000kg.
-- hoặc thuộc loại 'Container'.
select license_plate, vehicle_type, max_payload
from vehicle_details
where max_payload > 5000
   or vehicle_type = 'Container'; 

-- Câu 2 (5đ): 
-- Lấy:
-- 	Họ và tên đầy đủ.
-- Số điện thoại.
-- của các tài xế:
-- có Rating từ 4.5 đến 5.0.
-- và số điện thoại bắt đầu bằng '090'.
select full_name, phone_number
from shippers
where rating between 4.5 and 5
  and phone_number like '090%';
  
-- Câu 3 (5đ): 
-- Hiển thị danh sách vận đơn ở trang thứ 2.
-- Điều kiện:
-- mỗi trang có 2 bản ghi
-- sắp xếp giảm dần theo Shipment Value
select * 
from shipments
order by shipment_value desc
limit 2 offset 2;

-- PHẦN 3: TRUY VẤN DỮ LIỆU NÂNG CAO

-- Câu 1 (6đ): 
-- Hiển thị:
-- Họ tên tài xế
-- Mã vận đơn
-- Tên hàng hóa
-- Phí vận chuyển
-- Ngày điều phối
select s.full_name, sm.shipment_id, sm.product_name, d_o.shipping_fee, d_o.assigned_time
from delivery_orders d_o
join shipments sm on d_o.shipment_id = sm.shipment_id
join shippers s on d_o.driver_id = s.driver_id;

-- Câu 2 (7đ): 
-- Tính tổng phí vận chuyển của mỗi tài xế.
-- Chỉ hiển thị:
-- các tài xế có tổng phí vận chuyển > 3.000.000 VNĐ
select s.full_name, sum(d_o.shipping_fee)
from delivery_orders d_o
join shippers s on d_o.driver_id = s.driver_id
group by d_o.driver_id
having sum(d_o.shipping_fee) > 3000000;

-- PHẦN 4: INDEX VÀ VIEW 

-- Câu 1 (5đ): Tạo một Composite Index tên: idx_shipment_status_value 
-- trên bảng Shipments gồm:
-- Shipment Status
-- Shipment Value
create index idx_shipment_status_value on Shipments(shipment_status, shipment_value);

-- Câu 2 (5đ): Tạo một View tên:  vw_driver_performance 
--  Hiển thị: 
-- Họ tên tài xế
-- Tổng số đơn đã nhận
-- Tổng doanh thu phí vận chuyển
-- Không tính các đơn có trạng thái: Cancelled 
create view vw_driver_performance  as
select s.full_name, count(d_o.order_id), sum(d_o.shipping_fee)
from shippers s 
join delivery_orders d_o on s.driver_id = d_o.driver_id
group by d_o.driver_id;

select *
from vw_driver_performance;

-- PHẦN 5: TRIGGER

-- Câu 1 (10đ): Tạo Trigger: trg_after_delivery_finish 
-- Khi Order Status  được cập nhật thành Finished, Hệ thống tự động thêm 1 bản ghi vào Delivery_Log với: 
-- Current Location = 'Destination Point'
-- Log Time = thời gian hiện tại
-- Note = 'Delivery Completed Successfully'
delimiter //

create trigger trg_after_delivery_finish 
after update on delivery_orders
for each row
begin
	if new.order_status = 'Finished' then
		insert into delivery_log (order_id, current_location, log_time, note) values 
        (old.order_id, 'Destination Point', current_timestamp(), 'Delivery Completed Successfully');
	end if;
end //

-- Câu 2 (5đ): Tạo Trigger: trg_update_driver_rating 
-- Khi một đơn hàng được cập nhật trạng thái: Finished
-- Tự động:
-- cộng thêm 0.1 điểm rating cho tài xế
-- điểm tối đa không vượt quá 5.0

create trigger trg_update_driver_rating 
after update on delivery_orders
for each row
begin 
	if new.order_status = 'Finished' then
		update shippers
        set rating = rating + 0.1
        where driver_id = old.driver_id;
	end if;
end //

delimiter ;

-- PHẦN 6: STORED PROCEDURE

-- Câu 1 (15đ): Tạo Procedure: sp_check_payload_status 
-- Nhận vào Order ID
-- Kiểm tra:
-- trọng lượng thực tế của hàng
-- và trọng tải tối đa của phương tiện
-- 	Trả về OUT parameter:
-- 'Overloaded'
-- 'Fully Loaded'
-- 'Safe'
delimiter //

create procedure sp_check_payload_status (
	in p_order_id int, 
    out parameter enum('Overloaded', 'Fully Loaded', 'Safe')
)
begin 
	declare p_actual_weight int;
    declare p_max_payload int;
    
    select sm.actual_weight into p_actual_weight 
    from shipments sm
    join delivery_orders d_o on sm.shipment_id = d_o.shipment_id
    where d_o.order_id = p_order_id;
    
    select v.max_payload into p_max_payload
    from vehicle_details v
    join delivery_orders d_o on v.driver_id = d_o.driver_id
    where d_o.order_id = p_order_id;
    
    if p_actual_weight > p_max_payload then 
		set parameter = 'Overloaded';
	elseif p_actual_weight < p_max_payload then 
		set parameter = 'Safe';
	else 
		set parameter = 'Fully Loaded';
	end if;
end //

-- Câu 2 (5đ):  Tạo Procedure: sp_reassign_driver 
-- Chức năng:
--  đổi tài xế giao hàng cho một đơn hàng.
-- Yêu cầu:
-- sử dụng Transaction
-- COMMIT nếu thành công
-- ROLLBACK nếu lỗi
create procedure sp_reassign_driver(in p_order_id int, in p_new_driver_id int, in p_new_vehicle_id int)
begin
    declare exit handler for sqlexception
    begin
        rollback;
    end;

    start transaction;
        update Delivery_Orders
        set driver_id = p_new_driver_id,
            vehicle_id = p_new_vehicle_id
        where order_id = p_order_id;
    commit;
end //

delimiter ;










