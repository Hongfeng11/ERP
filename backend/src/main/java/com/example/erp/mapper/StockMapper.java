package com.example.erp.mapper;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.example.erp.entity.StockItem;
import org.apache.ibatis.annotations.Update;
import org.apache.ibatis.annotations.Param;
import java.math.BigDecimal;
public interface StockMapper extends BaseMapper<StockItem> {
 @Update("UPDATE stock_items SET quantity = quantity - #{quantity} WHERE id = #{id} AND quantity >= #{quantity}") int deduct(@Param("id") Long id,@Param("quantity") BigDecimal quantity);
}
