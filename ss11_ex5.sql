-- procedure phụ: dò giường trống
drop procedure if exists findemptybed;

delimiter //
create procedure findemptybed(
    in p_dept_id int,
    out p_bed_id int
)
begin
    select bed_id into p_bed_id
    from beds
    where dept_id = p_dept_id and patient_id is null
    limit 1;
end //
delimiter ;

-- procedure master: chuyển giường
drop procedure if exists transferbed;

delimiter //
create procedure transferbed(
    in p_patient_id int,
    in p_dept_id int,
    out p_new_bed_id int,
    out p_message varchar(200)
)
begin
    declare v_status varchar(20);
    declare v_old_bed int;
    declare v_dept_name varchar(100);

    select status into v_status
    from appointments
    where patient_id = p_patient_id
    order by appointment_id desc
    limit 1;

    if v_status = 'Completed' then
        set p_new_bed_id = null;
        set p_message = 'Tu choi: Benh nhan da xuat vien';
    else
        select dept_name into v_dept_name
        from departments
        where dept_id = p_dept_id
        limit 1;

        if v_dept_name is null then
            set p_new_bed_id = null;
            set p_message = 'Tu choi: Khoa khong ton tai';
        else
            call findemptybed(p_dept_id, p_new_bed_id);

            if p_new_bed_id is null then
                set p_message = concat('Tu choi: Khoa ', v_dept_name, ' da het giuong');
            else
                select bed_id into v_old_bed
                from beds
                where patient_id = p_patient_id
                limit 1;

                update beds set patient_id = null where bed_id = v_old_bed;
                update beds set patient_id = p_patient_id where bed_id = p_new_bed_id;

                set p_message = concat('Chuyen thanh cong sang giuong ', p_new_bed_id);
            end if;
        end if;
    end if;
end //
delimiter ;

-- kiểm thử

-- 1. chuyển khoa thành công
set @new_bed = null; set @msg = '';
call transferbed(1, 2, @new_bed, @msg);
select @new_bed, @msg;

-- 2. bẫy hết giường trống
set @new_bed = null; set @msg = '';
call transferbed(2, 3, @new_bed, @msg);
select @new_bed, @msg;

-- 3. bẫy bệnh nhân đã xuất viện
set @new_bed = null; set @msg = '';
call transferbed(2, 1, @new_bed, @msg);
select @new_bed, @msg;

-- 4. dept_id không tồn tại
set @new_bed = null; set @msg = '';
call transferbed(1, 999, @new_bed, @msg);
select @new_bed, @msg;
