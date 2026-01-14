use bai_01;

-- Tạo Stored Procedure add_user(username, email, created_at) thực hiện INSERT vào users
delimiter $$
create procedure add_user(
    in p_username varchar(50),
    in p_email varchar(100),
    in p_created_at date
)
begin
    insert into users (username, email, created_at)
    values (p_username, p_email, p_created_at);
end $$
delimiter ;


-- Tạo trigger BEFORE INSERT trên users:
delimiter $$
create trigger before_user_insert
before insert on users
for each row
begin
    -- Kiểm tra email phải chứa '@' và '.'
    if new.email not like '%@%' or new.email not like '%.%' then
        signal sqlstate '45000'
        set message_text = 'Invalid email format';
    end if;

    -- Kiểm tra username chỉ chứa chữ cái, số và underscore
    if new.username regexp '^[A-Za-z0-9_]+$' = 0 then
        signal sqlstate '45000'
        set message_text = 'Invalid username format';
    end if;
end $$
delimiter ;

-- Gọi procedure với dữ liệu hợp lệ và không hợp lệ để kiểm thử.
call add_user('alice_123', 'alice@example.com', '2026-01-14');

-- SELECT * FROM users để xem kết quả.
select * from users;