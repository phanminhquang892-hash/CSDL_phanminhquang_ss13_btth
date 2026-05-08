use btth;

-- phân tích:
-- sử dụng before insert
-- vì cần kiểm tra dữ liệu và tính toán trước khi lưu vào service_usages

-- các biến cần dùng:
-- v_price -> lưu giá dịch vụ
-- v_balance -> lưu số dư ví
-- v_status -> lưu trạng thái ví

-- xóa trigger cũ nếu có
drop trigger if exists autodeductwallet;

delimiter //

-- tạo trigger tự động trừ tiền ví
create trigger autodeductwallet
before insert on service_usages
for each row
begin

	declare v_price decimal(10,2);
    declare v_balance decimal(10,2);
    declare v_status varchar(20);

	-- lấy giá dịch vụ
	select price
    into v_price
    from services
    where service_id = new.service_id;

	-- lấy thông tin ví bệnh nhân
	select balance, status
    into v_balance, v_status
    from wallets
    where patient_id = new.patient_id;

	-- kiểm tra ví bị khóa
	if v_status = 'inactive' then

		signal sqlstate '45000'
        set message_text = 'that bai: vi tra truoc dang bi khoa';

	end if;

	-- kiểm tra số dư không đủ
	if v_balance < v_price then

		signal sqlstate '45000'
        set message_text = 'that bai: so du vi khong du de thanh toan';

	end if;

	-- gán giá thực tế vào bảng service_usages
	set new.actual_price = v_price;

	-- trừ tiền trong ví
	update wallets
    set balance = balance - v_price
    where patient_id = new.patient_id;

end //

delimiter ;

-- kiểm thử 1
-- giao dịch hợp lệ
insert into service_usages(
	patient_id,
    service_id
)
values(
	1,
    1
);

-- kiểm tra ví đã bị trừ tiền
select * from wallets
where patient_id = 1;

-- kiểm thử 2
-- ví bị khóa
insert into service_usages(
	patient_id,
    service_id
)
values(
	2,
    1
);

-- kiểm thử 3
-- số dư không đủ
insert into service_usages(
	patient_id,
    service_id
)
values(
	3,
    2
);