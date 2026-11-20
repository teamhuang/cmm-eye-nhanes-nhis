# 研究设计审计与拒稿后重分析报告

**日期**：2026-11-10
**性质**：Scientific Reports 桌拒后的探索性重分析（全部新分析均在拟合前冻结于 `analysis/analysis_plan_postrejection_2026-11-10.md`，原 2026-10-28 计划保留不变）
**数据/代码**：本地完整保留（NHANES 2005–2008 全部 XPT、NHIS 2023 adult23、22+3 个脚本）；R 4.3.3 + survey 4.4.8 与原文一致
**复现锚点**：S0 样本 CMM3→白内障手术 OR = 1.2063（原文 1.21）✓；NHIS 1.345（原文 1.35）✓ —— 环境可复现

---

## 一、设计审计发现（按严重程度排序）

### A1. 分母标注错误 —— 必须改
构建脚本从未筛选体检状态：**7,081 是全部受访（interviewed）≥40 岁者，其中 6,797 人完成体检**（RIDSTATR==2 且 WTMEC2YR>0；2005–06 周期 2,934 人、2007–08 周期 3,863 人），284 人仅受访未体检。原文"7,081 examined"错误，与既往 NHANES 眼科研究（7,081 参与者 / 6,797 体检者）的口径冲突。改为"7,081 participants aged ≥40 years, of whom 6,797 were examined"。

### A2. "医疗可及性调整"使用了错误变量 —— 必须撤回
原稿 §3.5 的"access-adjusted OR 1.18 (1.01–1.38)"来自 `10_svyglm_all.R` 中的 `access` 变量，其构建用的是 **VIQ056 = "白天在熟悉地方驾驶有困难"**（视力功能变量），并非眼科服务利用；NHANES 2005–2008 的 VIQ 问卷**根本没有眼科检查利用条目**。视力功能变量很可能是碰撞变量/中介（白内障→视力下降→驾驶困难），该敏感性分析不仅标签错误，概念上也无效。**撤回，替换为**：NHANES 保险（HIQ011，本轮已从 CDC 下载 HIQ_D/E）、NHIS 保险（NOTCOV_A）+ 过去 12 个月眼科检查（EYEEX12M_A），并明确标注为诊断/就医可及性敏感性分析。

### A3. 完整病例标准包含了非必要的变量 —— 已量化
在核心关联要求（体检、结局、年龄/性别/教育/吸烟）之外，原完整病例集还要求：CRP（仅多损失 **3 人**）、PIR 收入（多损失 **397 人**）、血脂（多损失 **265 人**）。顾问意见担心的"CRP 排除"本身影响极小；真正的样本损失来自 PIR 和血脂。CRP 只在中介分析需要，PIR 只在收入敏感性分析需要，血脂只在 CMM4 需要。

### A4. 主文稿与代码的另一处口径不一致 —— 需修正表述
原稿 §2.5 称收入"仅用于 NHANES 特异性敏感性分析（M3）"，但 CMM4 主分析代码（`10_svyglm_all.R` B 节）实际**包含了 PIR**：原文 Table 2 的 1.12 (0.99–1.26) 是含 PIR 的估计；不含 PIR 时同一样本为 1.13 (1.00–1.27)。Methods 需如实写明 CMM4 模型的调整集。

### A5. 眼底照片无专用子样本权重 —— 维持原有 caveat
OPXRET_D/E 共 222 列，**无任何权重变量**；全样本体检权重（WTMEC2YR/2）是唯一可用权重。原文 caveat 恰当，但需补充本轮量化的可分级选择偏倚（见第三节）。

### A6. 本轮新发现并修复的一个数据构建 bug
`23_build_extended.py` 初版合并 OPXRET 时保留了旧版右眼 AMD 列（suffix 冲突），已修复为 worse-eye（OPDUARM/OPDULARM）口径后重跑；最终结果不受影响。记录在此以示审计轨迹。

---

## 二、三个关键问题的答案

### 问题 1：不要求 CRP/PIR/血脂完整后，样本增加多少？估计是否改变？

| 样本 | 定义 | n | 白内障手术事件 |
|---|---|---|---|
| S0 | 原文完整病例（CMM4+CRP+PIR） | 5,366 | 698 |
| S1 | CMM4 关联样本（去掉 CRP/PIR） | 5,766 | 753 |
| **S2** | **CMM3 关联样本（再去掉血脂）** | **6,031（+665，+12.4%）** | **791** |

主要调整集（年龄样条+性别+教育+吸烟）下的估计：

| 暴露→结局 | S0 | S1 | S2 | ΔlogOR(S2−S0) |
|---|---|---|---|---|
| CMM3→白内障手术 | 1.21 (1.04–1.40) | 1.18 (1.03–1.36) | **1.19 (1.04–1.36)** | −0.015 ✓稳定 |
| CMM3→AMD自报 | 1.05 (0.84–1.32) | 1.13 (0.93–1.38) | 1.13 (0.93–1.37) | +0.071 ✓稳定（仍不显著） |
| CMM4→白内障手术（无PIR） | 1.13 (1.00–1.27) | 1.12 (1.00–1.25) | — | — |
| CMM4→AMD自报（无PIR） | 1.15 (1.00–1.33) | 1.19 (1.05–1.35) | — | — |

**结论**：按预定稳定标准（方向不变、|ΔlogOR|<0.10、CI 重叠），关联对样本定义稳健，**采用 S2（n=6,031）作为新主关联样本**；CRP 中介分析保留在 CRP 完整样本。注意两个副产品：NHANES 自报 AMD 的点估计从 1.05 移向 1.13（仍不显著），说明原"无效"估计部分由选择性样本驱动；CMM4→AMD 在 S1 上名义显著（1.19, 1.05–1.35），属探索性，不宜作为主线。

### 问题 2：糖尿病、高血压、肥胖各自解释多少？组合有无额外信息？

**相互调整的单病主效应模型（白内障手术）：**

| 疾病 | NHANES S2 OR (95% CI) | NHIS OR (95% CI) |
|---|---|---|
| 糖尿病 | **2.23 (1.72–2.90)** | **1.89 (1.65–2.16)** |
| 高血压 | 0.97 (0.73–1.28) | 1.25 (1.12–1.40) |
| 肥胖 | 0.88 (0.70–1.12) | 1.09 (0.98–1.22) |

**设计化 Wald 检验（两调查一致）：**
- 计数 vs 主效应（三病等系数约束）：NHANES χ²=38.4, p=4.5×10⁻⁹；NHIS χ²=36.2, p=1.4×10⁻⁸ → **等权重计数假设在两个独立调查中均被强烈拒绝**；
- 主效应 vs 饱和组合（无交互）：p=0.93 / 0.43 → logit 可加模型足够，无需交互；
- 8 组合细胞全部报告（无稀疏细胞：最小 n=159；AMD 有两个细胞事件<10 已标注）。含糖尿病组合 OR 1.6–2.7，不含糖尿病组合基本无效应（NHANES H/O/HO ≈ 0.87–1.00）。

**增量预测价值（10 折 CV，种子 20261110，加权 AUC）：**

| 模型 | NHANES AUC | NHIS AUC |
|---|---|---|
| 基础（年龄/性别/教育/吸烟） | 0.8855 | 0.8648 |
| +CMM3 计数 | 0.8859（+0.0004） | 0.8684（+0.0037） |
| +三病分量 | 0.8871（+0.0017） | 0.8698（+0.0050） |
| +饱和组合 | 0.8862 | 0.8697 |

校准斜率均≈1.0。**计数的增量预测价值可忽略，分量略优于计数**；年龄主导预测。标准化患病率（NHIS，计数模型 g-computation）：CMM3=3 vs 0 的绝对差 +9.6 个百分点（分量模型 +10.5）；NHANES +3.5/+4.5 个百分点。

**结论**：CMM3–白内障手术关联**主要由糖尿病驱动**，高血压仅在诊断-based 口径（NHIS）下有贡献，肥胖无贡献；计数是一个统计上被拒绝的等权重简化，掩盖了组成异质性，且几乎没有超出单病分量的增量信息。这是可重复、可检验的核心科学发现，比"计数显著"更有价值。

### 问题 3：加入 SES/医疗可及性后，两调查方向是否仍一致？

CMM3→白内障手术，逐 rung 调整（可用病例，n 已记录）：

| 模型 | NHANES OR (95% CI) | NHIS OR (95% CI) |
|---|---|---|
| M2 主要集 | 1.19 (1.04–1.36) | 1.35 (1.27–1.43) |
| M4 +种族/族裔（4 类协调） | 1.21 (1.06–1.39) | 1.37 (1.29–1.45) |
| M5 +收入贫困比（截断5） | 1.22 (1.05–1.42), n=5,599 | 1.37 (1.29–1.45) |
| M6 +保险 | 1.22 (1.05–1.42), n=5,596 | 1.37 (1.29–1.45), n=17,591 |
| M7 +12个月内眼科检查（仅NHIS） | — | 1.34 (1.26–1.42), n=17,576 |

**结论**：合理 SES 与可及性调整**不削弱、反而略增强**关联；两调查在每一共同 rung 方向一致。残余混杂（测量到的 SES/可及性）不能解释关联；跨调查效应量差距（1.22 vs 1.34）仍存在，与暴露测量口径差异一致（测量 vs 诊断）。AMD 不一致格局不变：NHIS 各 rung 均显著（1.21–1.26），NHANES 各 rung 均不显著（1.05–1.14）。

---

## 三、次要结果：客观 AMD 与可分级选择偏倚

- 可分级选择偏倚（6,089 名体检且 CMM3 完整者）：**不可分级 813 人明显更老、更病**——年龄 61.1 vs 56.1 岁，糖尿病 20.4% vs 10.5%，白内障手术史 20.9% vs 8.8%，CMM3 均值 0.87 vs 0.68（加权）。客观 AMD 的 null 必须带此 caveat。
- 扩大样本客观 AMD（worse-eye，n=5,273，401 例 any-ARM / 48 例 late）：CMM3→any-ARM **1.02 (0.85–1.24), p=0.79**；late 0.89 (0.59–1.35)。与原 4,722 人样本的 null 一致且事件更多——"客观分级无关联"结论稳健，但受选择偏倚限制。

---

## 四、按预定规则的决策：采用方案 A（白内障手术史主线）

预定规则核对：Q1 稳定 ✓；组合异质性跨调查可重复（糖尿病主导 + 等系数约束双双被拒）✓ → **方案 A**。

但方案 A 的核心贡献必须重新表述：**不是"多病共存计数与白内障手术相关"，而是"多病共存计数掩盖了疾病组成的异质性——关联主要由糖尿病驱动，等权重计数在两个独立全国调查中均被拒绝，且计数几乎没有增量预测价值"**。这是一个有方法学锋芒、诚实报告阴性结果（肥胖无效应、计数增量≈0、AMD 不一致、CRP 无中介）的流行病学故事，直接回应 SR 对 valid finding 与原创性的质疑。

候选标题方向：
- *Diabetes-driven association between cardiometabolic multimorbidity and history of cataract surgery: disease composition vs count in two US national surveys*
- *Cardiometabolic multimorbidity, disease combinations, and history of cataract surgery: evidence from two US national surveys*

全文统一使用 **history of cataract surgery / cataract surgery prevalence**，不用 incident cataract / risk of developing。

---

## 五、下一步执行清单（论文重写阶段）

1. **Methods 三层标注**：2026-10-28 预设分析（CMM4、CRP）→ 后续扩展（CMM3 跨调查）→ 2026-11-10 拒稿后探索性重分析（本轮全部）；附本轮冻结计划文件。
2. **修正 A1–A4**：分母 6,797 examined；撤回 VIQ056"可及性"分析并以保险/眼科检查替代；如实写明 CMM4 含 PIR；主关联样本改为 S2（6,031），CRP 样本独立。
3. **DAG 图**：区分混杂（年龄/性别/种族/SES/吸烟）、可及性（诊断与手术 uptake 的共同原因，兼碰撞风险）、视力功能（中介/碰撞，不调）。
4. **主图 4 幅左右**：①两调查疾病组合 OR 森林图（8 细胞）；②计数 vs 分量 vs 饱和模型比较（Wald + ΔAUC）；③SES/可及性调整阶梯；④标准化绝对患病率。CRP 中介移至补充。
5. **讨论主线**：糖尿病-白内障已知联系的再确认 + 对 CMM 计数文献等权重假设的正式检验 + 测量口径（诊断 vs 测量高血压）的解释价值 + AMD 自报与客观分级差异 + 全部局限（横断面、手术史≠发病、可分级选择、CRP 单时点）。
6. **投稿前**：STROBE 核对、代码仓库更新（脚本 22–24 + v2_* 结果 + 本轮计划）、文献更新、期刊匹配（眼科流行病学/临床眼科方向；投稿前核对最新中科院/JCR 分区与收稿范围）、Cover Letter 如实说明拒稿后重分析。

**风险提示（诚实原则）**：本轮所有新分析都是探索性的；方案 A 的竞争力来自"组成异质性可重复 + 计数假设被正式拒绝"的方法学贡献，而非更大的效应量。若目标期刊审稿人认为糖尿病-白内障联系过于已知，故事需落在"多病共存测量与解释"的方法学框架上。二区是目标不是保证。

---

## 六、本轮文件与复现

| 文件 | 内容 |
|---|---|
| `analysis/analysis_plan_postrejection_2026-11-10.md` | 拟合前冻结的重分析计划（含决策规则） |
| `analysis/scripts/22_audit_discovery.py` | 只读发现：分母、备选样本量、变量标签 |
| `analysis/scripts/23_build_extended.py` | 扩展数据集构建（NHIS 重建与原文逐列一致 ✓） |
| `analysis/scripts/24_audit_models.R` | 全部新模型（锚点复现 PASS；最终运行无警告） |
| `analysis/output/v2_q1_sample_stability.csv` | 问题 1 |
| `analysis/output/v2_q2_combination_{cells,ors}.csv`、`v2_q2_wald_tests.csv` | 问题 2 组合与检验 |
| `analysis/output/v2_q2_cv_{folds,summary}.csv`、`v2_q2_standardised_prevalence.csv` | 问题 2 增量价值 |
| `analysis/output/v2_q3_ses_access_ladder.csv` | 问题 3 |
| `analysis/output/v2_q5_{gradable_selection,objective_amd_enlarged}.csv` | 选择偏倚与客观 AMD |
| `analysis/output/v2_run_log.txt` | 完整运行日志 |
| `data/raw/nhanes/HIQ_D.xpt`、`HIQ_E.xpt` | 本轮新下载（CDC 公开，2026-11-10） |

复现顺序：`22 → 23 → 24`（R 暂存 C:/ops2/output，结果回拷 analysis/output）。CV 种子 20261110；R 4.3.3 / survey 4.4.8 / Python 3.10。

---

## 补充（同日晚）：A7 与 v2 稿件复核

### A7. Table 1 性别行标签错误 —— 本轮新发现，v2 中已修正
原制表管线（`sr2_table1_weighted.csv`）把女性占比写进了 "Male, %" 行：原文 Table 1 "Male 52.2 / 51.6" 实为女性占比，因制表时对 `svymean(~male)` 的结果取了 1−male 并保留了 Male 标签。直接计算 `svymean(~male)` 的正确值：NHANES 47.8%（S0 出版样本）/ 47.5%（S2）；NHIS 48.4%。**v2 Table 1 已改为 Male 47.5 / 48.4**（复算见 `v2m_table1.csv`，脚本 26 §1）。该错误只影响描述性表格标签，不影响任何回归估计。

### A8. "S2 完成者 vs 受检排除者"对比补登（Amendment B）
§3.1 所用无权重描述对比（6,031 完成 vs 766 受检未完成：年龄 59.77 vs 65.46 岁；糖尿病 15.9% vs 21.2%；高血压 26.1% vs 37.1%；肥胖 37.5% vs 40.0%；白内障手术史 13.1% vs 26.1%；自报 AMD 3.8% vs 6.5%）原为会话内计算，现已固化为 `27_completer_comparison.py` → `v2m_completer_comparison.csv`，并在冻结计划中追加带日期的 Amendment B（拟合后登记，仅描述性，不改变 §6 决策）。

---

## 七、v2 稿件（眼科2_v2.md）数字来源映射

| 稿件位置 | 数字/内容 | 输出文件（analysis/output/） | 生成脚本 |
|---|---|---|---|
| 标题、摘要、引言、讨论 | 本会话撰写 | — | — |
| §2.1 样本与三层标注 | 7,081 受访→6,797 受检（2,934+3,863；284 仅受访）；S0 5,366 / S1 5,766 / S2 6,031 | `v2m_denominator_check.csv`、`v2m_flow_chain.csv`（末行 MATCH=S2） | 22（分母）、25（链）、23（样本） |
| Table 1 | S2/NHIS 全部加权特征 | `v2m_table1.csv`、`v2m_prevalence_s2.csv` | 26 §1/§8（A7 修正后 Male=47.5/48.4） |
| §3.1 完成者对比 | 59.8/65.5 等 | `v2m_completer_comparison.csv` | 27（Amendment B） |
| §3.2 family-1（CMM4+PIR, S0） | 1.12 (0.99–1.26) / 1.15 (0.99–1.32)，Holm 0.12 | `v2m_family1_published_check.csv`（逐位复现已发布值） | 26 §2b，锚点 = `sr2_holm_family1_cmm4.csv` |
| §3.2 CRP 中介 | +0.525 (0.030)、直接 1.10/1.17、差值 +0.011/−0.020 | 已发布输出（`sr_apath_svyglm.csv`、`mediation.csv`、`sr2_mediation_boot_summary.csv`）沿用 | 02/11/13（未重算） |
| §3.3 稳定性 | S0 1.21 (1.04–1.40)→S1 1.18 (1.03–1.36)→S2 1.19 (1.04–1.36)；ΔlogOR −0.015 / +0.071 | `v2_q1_sample_stability.csv`（冻结） | 24 |
| Table 2B 主关联+Holm | 1.19 (1.04–1.36) p=.016/Holm .031；1.35 (1.27–1.43) 9.7e-22/3.9e-21；AMD 1.13 / 1.23 (Holm 5.2e-5) | `v2m_main_estimates.csv`（4 个锚点 PASS） | 26 §2 |
| Table 2B 合并 | 手术 FE 1.32 (1.25–1.39) 权重 16.9%、HK 1.28 (0.35–4.76)、I²=65.8% (p=.087)；AMD FE=RE 1.21 (1.11–1.32)/(0.70–2.08) | `v2m_meta_audit.csv` | 26 §3（沿用 07/13 配方） |
| §3.4/Table 3 组合、主效应、Wald | 8 细胞 + 主效应 + χ²=38.4/36.2 等 | `v2_q2_combination_cells.csv`、`v2_q2_combination_ors.csv`、`v2_q2_wald_tests.csv`（AMD 稀疏格 sparse=TRUE） | 24（冻结） |
| §3.4 血脂分解（S0，沿用发布） | 0.94 (0.72–1.21) 与 1.20 (1.03–1.40)；AMD 反向 1.01/1.54 | `sr2_cmm3_dys_joint.csv` | 13（未重算） |
| §3.5/Table 4A CV | AUC 0.8855→0.8859/0.8871；NHIS 0.8648→0.8684/0.8698；校准 0.998–1.010 | `v2_q2_cv_summary.csv` (+`v2_q2_cv_folds.csv`) | 24（种子 20261110） |
| §3.5/Table 4B 标准化患病率 | NHANES +1.07/−0.07、+2.22/+1.95、+3.45/+4.49；NHIS +2.92/+2.04、+6.13/+5.09、+9.60/+10.54 | `v2_q2_standardised_prevalence.csv` | 24 |
| §3.6 阶梯 | NHANES 1.19→1.21→1.22→1.22；NHIS 1.35→1.37→1.37→1.37→1.34（M5_uncapped 1.37）；AMD 各 rung | `v2_q3_ses_access_ladder.csv` | 24 |
| §3.7/Table 5 剂量+年龄 | 1.07/1.38/1.97（p=.030, 孤离 p=.18）；NHIS 1.15/1.62/2.66（p=.0017）；年龄层 1.04/1.39/1.13 与 1.67/1.39/1.26；交互 χ²=1.45/.48 与 8.25/.016；跨调查 z=−1.43 p=.15 | `v2m_dose_levels.csv`、`v2m_age_strata.csv`、`v2m_age_interaction.csv`（NHIS 数值与旧文逐位一致） | 26 §4/§5 |
| §3.8 自报口径 | 45.6% vs 26.1%；1.24 (n=6,025)、1.27 (n=5,844)、≥45 1.18 (n=5,235) | `v2m_selfrep.csv` + `nhanes_ext_selfrep.csv`（25 构建） | 26 §7（19 配方） |
| §3.8 IPC | 1.185 (1.033–1.359)；比值中位 0.71/max 4.11；ESS 3,760；截尾 1.19 | `v2m_ipc.csv` | 26 §6（17 配方） |
| §3.8 客观 AMD | 6,089 中可分级 5,276（86.6%）；不可分级 813 人 61.1/20.4/20.9/0.87 vs 56.1/10.5/8.8/0.68（加权）；any-ARM 1.02 (0.85–1.24) n=5,273/401；late 0.89 (0.59–1.35)/48 | `v2_q5_gradable_selection.csv`、`v2_q5_objective_amd_enlarged.csv` | 24（worse-eye 修复见 A6） |
| 撤回项（A2） | VIQ056"可及性"分析撤回；替代 = M6 保险 / M7 眼科检查 | `HIQ_D/E.xpt`（2026-11-10 下载） | 24 §Q3 |

**本会话新增文件清单**：
- 脚本：`analysis/scripts/25_manuscript_v2_build.py`、`26_manuscript_v2_numbers.R`、`27_completer_comparison.py`
- 输出：`v2m_flow_chain.csv`、`v2m_denominator_check.csv`、`v2m_table1.csv`、`v2m_main_estimates.csv`、`v2m_family1_published_check.csv`、`v2m_meta_audit.csv`、`v2m_dose_levels.csv`、`v2m_age_strata.csv`、`v2m_age_interaction.csv`、`v2m_ipc.csv`、`v2m_selfrep.csv`、`v2m_prevalence_s2.csv`、`v2m_completer_comparison.csv`、`nhanes_ext_selfrep.csv`
- 稿件：`眼科2_v2.md`（v2 全文）、`Cover_Letter_v2.md`
- 计划文件：追加 Amendment B（拟合后登记性说明）

**剩余待办（§五清单延续）**：
1. 4 幅主图（matplotlib，沿用 04/12/21 风格）+ 图 S1 更新为 examined 口径 + 补充 DAG 图（S2）；
2. 补充材料 v2（按稿件 §Supplementary material 的 S1–S11 编号；CRP 中介由主文移交）；
3. STROBE 逐条核对；
4. `github_repo` 打 v1.0.7（新增脚本 22–27 与全部 v2 输出、冻结计划与 Amendment A/B）；
5. 期刊匹配（眼科流行病学/临床眼科方向；投稿前核对最新中科院/JCR 分区与收稿范围），Cover Letter 落款定稿。

---

## 八、审稿回应轮补强（Amendment C）与诚实披露（同日第二轮）

背景：针对本轮审稿建议，以脚本 `28_v2_reinforce_models.R` + `29_v2_reinforce_build.py`（seed 20261110）补做八项强化分析，全部输出前缀 `v2r_*`，稿件中一律标注 **post-rejection exploratory**。计划文件于**运行完成后**以带日期的 Amendment C 追加登记（append-only，不改前文）；稿件 §2.1 按"运行后追加、明示 post hoc"口径披露，并已移除任何不可证的先后声称。

### C1. VIQ 代码簿核验与 NHANES composite 的废弃（脚本 29 修正）
- 代码簿核验：`VIQ031` 是自评视力条目（"General condition of eyesight"，1–5，9=拒绝）；`VIQ071` 是"曾接受白内障手术"。NHANES 2005–2008 视觉问卷**不存在白内障诊断条目**。
- 结论：起草中期出现过的 NHANES "手术∪诊断" 复合结局为无效构建，在任何数字进入稿件之前即废弃；稿件中唯一的组合结局是 NHIS 复合。代码簿证据（VIQ_D/E 变量标签与取值分布）随档案归档；`v2r_*` 输出中不存在 NHANES composite。

### C2. NHIS 复合结局：skip 规则实证与一致性自检
- skip 规则实证：2023 Sample-Adult 全文件中报告手术的 4,330 人 100% 未被问诊断条目 → 设计上事件不相交；分析样本复合 6,113 事件 = 4,059 手术 + 2,054 仅诊断；加权患病率 28.75%（见 `v2r_*` 与补充 S7 交叉表）。
- 日志自检：`composite-file cat_surg == cataract_surg wherever both known: PASS`。
- 复合轮全套复刻且更强：count OR 1.40 (1.33–1.47)；等系数 χ²(2)=49.90 → F(2,596)=24.9523, P=3.919e-11；count-结构 χ²(6)=51.80 → F(6,592)=8.633, P=5.098e-9；可加性 ns；组内对比与标准化患病率（D−H +5.1 pp [0.7, 9.2]）全列 `v2r_*`。

### C3. 设计校正 F 检验：显式约束矩阵 + 12 个 χ² 锚点全复现
- 约束以显式矩阵写入（等系数 q=2；可加性 q=4；count-结构 q=6：D=H=O=β、DH/DO=2β、DHO=3β；另登录等价"清理基"以证 χ² 不随基选择变化）；F=χ²/q，分母用设计残差 df（`survey::regTermTest` 约定）。
- 锚点：日志行 `== A: Wald engine anchors ALL PASS (chi2 reproduced within 1e-6) ==`（对冻结 `v2_q2_wald_tests.csv` 全部 12 锚点）。
- 核心数值：NHANES 等系数 χ²=38.428 → F(2,20)=19.2141, P=2.208e-5；NHIS χ²=36.222 → F(2,596)=18.1111, P=2.313e-8；count-结构 NHANES χ²=43.659 → F(6,16)=7.276, P=6.99e-4；NHIS χ²=41.95 → F(6,592)=6.992, P=3.36e-7；可加性均 ns（NHANES F(4,16)=0.221, P=0.923；NHIS F(4,592)=0.964, P=0.427）；S2c 等系数 F(2,20)=18.527, P=2.802e-5；AMD 全族 ns。
- 解释边界（已写入稿件 2.6/3.4/讨论）：被拒的是"等 logit 系数约束"；不得表述为"count 误分类患者"，预测问题由第 8 项 CV 单独回答。

### C4. 组内对比、标准化患病率 bootstrap、S2c、HTN 阶梯
- 组内对比（同 count 内 OR 比值）：`v2r_within_count_contrasts.csv`（稿件 Table 3/讨论引用：NHANES count-1 D 2.50 [1.47–4.26] vs H 1.00 / O 0.87；NHIS 复合 D vs H 1.48、D vs O 1.59 等）。
- 标准化患病率 uncertainty：10.6 已有 g-computation 点估计（脚本 22–24 冻结），本轮补 PSU-within-strata 百分位 bootstrap CI（B=300，seed 20261110，乘数权重逐条保留）→ `v2r_std_cells.csv`、`v2r_std_diffs.csv`（Fig 2/Table S8 源）。
- S2c：去掉 AMD 完整性要求，n=6,076（805 事件），CMM3→手术 1.1888 [1.0401–1.3588]。
- HTN 阶梯（同一样本 n=6,023/789 事件）：measured 1.1889 [1.0370–1.3630]（26.13/22.08%）、told 1.2370 [1.0679–1.4329]（45.58/41.13%）、treat-aware 1.2321 [1.0593–1.4331]（55.06/49.29%，未加权/加权）→ `v2r_htn_ladder.csv`、`v2r_htn_prev.csv`（稿件 Table 7/Fig 3；"定义改变患病率而非效应"的拆解）。中介 bootstrap（第二轮配方，分层 PSU 重抽 1,000 次，100% 收敛；总效应 log-OR 的 bootstrap SE 与 Taylor 设计 SE 0.0708 验证一致，`sr2_mediation_boot*`）维持原状用于稿件 2.4。

### C5. in-fold CV 重跑与自检
- D2（主规格）：每折 age 样条基仅由训练折重建；折分配复刻脚本 24（日志自检 `D2 self-test: fold assignment reproduces script 24 folds (base-model AUC match) PASS`）；paired Δ → `v2r_cv_paired.csv`、`v2r_cv2_summary.csv`。
- D1（固定基敏感性）：16 组 Δ 与 D2 全部差 < 1e-4 → 稿件 Supplement S3。
- 摘要口径：count−base ≤0.004 AUC（NHANES +0.0004 [−0.002, +0.003]；NHIS +0.0037 [0.002, 0.005]）；components−count ≤0.002（NHIS +0.0014 [0.0006, 0.0021] 显著；NHANES +0.0012 ns）。

### C6. 运行日志浮点流诊断与"淬灭"
- 现象：冻结 Q 模型日志 `v2_run_log.txt`（mtime 04:04:17）尾部存在未节流的数值流（原始指数串）。
- 诊断证据：`C:/ops2/output/predict_svyglm_body.txt`（05:44:41）、`C:/ops2/output/probe2_flow.txt`（05:49:14）记录 g-computation `predict()` 调用路径的流式输出行为。
- 修复：脚本 28 将进度/警告全部重定向进日志并节流；最终干净日志 `C:/ops2/output/v2r_run_log.txt`（293 行，start 05:51:52，`V2-REINFORCE MODELS DONE in 2.58 min`，无浮点流）。

### C7. 时间戳证据与披露边界（先于 Amendment C 登记时记录）
| 时刻（mtime） | 事件 | 证据 |
|---|---|---|
| 03:51–04:41 | 脚本 22–27：冻结 Q 模型（`v2_run_log.txt` 04:04:17）与稿件支撑计算（`v2m_*`） | `analysis/output/v2_q*.csv`、`v2m_*.csv` |
| 04:57:54 | 冻结计划文件最后写入（当时 160 行，不含 Amendment C） | `analysis/analysis_plan_postrejection_2026-11-10.md` |
| 05:26 | 脚本 28 首轮补强运行 | 临时日志/探针 |
| 05:43:48 | 脚本 29 修订（代码簿核验 + composite 废弃） | `analysis/scripts/29_v2_reinforce_build.py` |
| 05:44:41 / 05:49:14 | 浮点流诊断探针 | `predict_svyglm_body.txt` / `probe2_flow.txt` |
| 05:51:46 → 05:51:52 | 脚本 28 最终保存并启动最终运行 | `28_v2_reinforce_models.R` |
| 05:54:27 | 最终运行结束（293 行干净日志）+ 输出回拷 H: | `v2r_run_log.txt`、`v2r_*.csv` |

结论：(i) **可证**：补强运行（05:26–05:54:27）晚于计划冻结（mtime 04:57:54）→ 稿件仅声称 "plan frozen before the reinforcement models were run"；(ii) **不可证**：Amendment A 对支撑计算（03:51–04:41，早于计划 mtime）的先后 → 稿件与 Cover Letter 对 A 不做任何先后声称，仅"以 dated amendment 注册"；(iii) 计划标题自述的 "BEFORE any new model fit" 全称同样不可由文件时间证明，本审计如实记录，不以编辑回溯方式改动计划前文。Amendment C 的登记本身即"运行后注册"（append-only；以本 append 写入时刻为准）。

### C8. 本轮新增文件与剩余待办
- 脚本：`28_v2_reinforce_models.R`、`29_v2_reinforce_build.py`（最终版）；计划：追加 Amendment C（运行后注册）；稿件：`眼科2_v2.md`（v2.1）、`Cover_Letter_v2.md` 重写（等系数 F + 约束矩阵 + 组内对比 + 标准化患病率 + S2c + HTN 阶梯 + NHIS 复合 + in-fold CV 全套，禁用措辞清零）。
- 输出：`v2r_wald / ors / within_count_contrasts / std_cells / std_diffs / cv_paired / cv2_summary / htn_ladder / htn_prev / skip_crosstab 等 v2r_*。
- 剩余待办（承接 §七）：STROBE 逐条核对；新 Fig 1–3（Fig 2 含 bootstrap CI）；补充材料 S1–S8 图表制作；`github_repo` 打 v1.0.7（脚本 28–29、v2r/v2m 全套输出、计划 + Amendments A–C）；期刊匹配与落款。

## 九、内审 P0 修正（Amendment D）：标准化患病率实现错误与 OOF 池化预测（同日第三轮，运行后注册）

**触发。** 模拟审稿者以 P0 提出：稿件报告标准化患病率 none ≈ 3.9%、D ≈ 52.4%，而饱和模型 OR(D vs none) = 2.50 —— OR 2.50 无论按可折叠性还是协变量混合解释都不可能支撑这一量级，且 none 的 3.9% 低于该 cell 观察加权患病率（8.1%）与全样本患病率（9.9%）在方向上即异常。审查者要求：证实 bug、给出修正值与生成脚本、核清 "3.9% vs 52.4% vs OR 2.50" 三方矛盾。

### D1. 根因（机制记述，与计划 Amendment D 第 1 条一致）

冻结脚本 28 的辅助层 `boot_std_cells` → `fit_std` / `cell_or_of` 把**参考组合 "none" 的自身项编码为 "(Intercept)"**。在 R treatment coding 下，参考水平没有自己的系数（其效应并入截距），因此该代码 (i) 对每个 none-cell 个体的线性预测值减去了截距（剥离基线），(ii) 对每个目标 cell 的评估又把 "(Intercept)" 当作 none 的 cell 效应再减去一次（错配加减）。结果：none cell 的 g-computed 患病率被大幅压低、其他 cell 被抬高，两尾同时撕裂。

**bug 实证**：`v2r_std_bug_evidence.csv` 用旧公式逐 cell 重算 24 个 cell，与存档 `v2r_std_cells.csv` 的最大绝对差 ≈ **5 × 10⁻¹⁴**（浮点噪声级）——证明存档值确由该错误公式生成，而非数据或模型拟合差异。

**不受影响（逐一验证，无需撤回）**：count/components 模型的标准化患病率（脚本 24 冻结，`v2_q2_standardised_prevalence.csv`——不经该公式路径）；饱和 OR/Wald/F 检验（Table 3）；组内 OR-ratio 对比（Table 5/S9）；CV 表；所有权重、定义阶梯与 SES 阶梯分析。撤回范围仅限于**组合 cell 的标准化患病率点值/区间与其组内绝对差**（`v2r_std_cells.csv`、`v2r_std_diffs.csv` → 由 `_fixed` 版本取代）。

### D2. 修正与补充脚本、时间线、PASS 清单

| 时刻（2026-11-10，mtime） | 事件 | 证据 |
|---|---|---|
| 07:08:53 启动 | 脚本 30 `30_v2_std_cells_fix.R`（修正 tau[none]=0；不改冻结脚本 28） | 日志 `v2s_run_log_fixed.txt`（17.9 KB） |
| — | PASS 1：饱和 log-OR 锚点 vs `v2r_ors.csv`，最大差 ≈ 2e-15 | 同上 |
| — | PASS 2：修正后每 cell 与逐个体 `predict(m, newdata=combo)` 路径一致，≈ 3e-17 | 同上 |
| — | PASS 3：旧公式精确复现存档 24 cell，≈ 5e-14 | 同上 + `v2r_std_bug_evidence.csv` |
| 07:19:50 启动 | 脚本 31 `31_v2_oof_pooled_metrics.R`（先复现再池化） | 日志 `v2q_run_log.txt`（9.0 KB） |
| — | PASS 4：折划分 + in-fold 基重拟合复现脚本 28 D2，160 组折模型 AUC vs `v2r_cv2_folds.csv` 最大差 4.4e-16 | 同上 |

两个脚本均以 R 4.3.3 运行、seed 20261110，产物先写 `C:/ops2/output/` 再回拷 `analysis/output/`。

### D3. 修正数字全表（旧 → 新；%。PSU-within-strata 百分位 bootstrap，300 重，seed 20261110）

**组合 cell 标准化患病率**（`v2r_std_cells.csv` → `_fixed.csv`）：

| Cell | NHANES cataract 旧 | 新 | NHIS cataract 旧 | 新 | NHIS composite 旧 | 新 |
|---|---|---|---|---|---|---|
| none | 3.86 (3.54–4.21) | **9.29 (8.51–10.10)** | 4.79 (4.43–5.20) | **16.08 (15.13–17.00)** | 7.90 (7.32–8.53) | **24.70 (23.54–25.81)** |
| D | 52.41 (45.77–56.52) | **16.05 (12.95–19.60)** | 44.12 (39.45–47.95) | **20.86 (17.06–24.70)** | 53.98 (49.97–57.51) | **32.80 (28.24–37.04)** |
| H | 44.06 | 9.29 | 40.45 | 17.61 | 48.84 | 27.33 |
| O | 42.70 | 8.46 | 38.20 | 15.76 | 47.91 | 26.39 |
| DH | 49.62 | 13.43 | 48.48 | 25.09 | 58.67 | 38.19 |
| DO | 50.39 | 14.12 | 44.82 | 21.51 | 56.58 | 35.74 |
| HO | 42.81 | 8.52 | 40.45 | 18.98 | 51.04 | 29.61 |
| DHO | 50.38 | **14.11 (11.17–17.21)** | 50.36 | **27.04 (24.68–29.21)** | 60.41 | **40.28 (37.95–42.72)** |

（未印 CIs 的 cell 均有完整区间于 CSV；稿件 3.4/S8 只加注主要 cell。）

**组内绝对差（pp；旧 `_diffs.csv` → `_diffs_fixed.csv`）**：

| 对比 | NHANES 旧→新 | NHIS cataract 旧→新 | NHIS composite 旧→新 |
|---|---|---|---|
| D−H (count 1) | +8.34→ **+6.76 (3.64–10.09)** | +3.67→ +3.24 (−0.82–7.22) | +5.14→ **+5.47 (0.68–10.00)** |
| D−O (count 1) | +9.70→ **+7.59 (4.55–11.02)** | +5.92→ +5.09 (1.03–9.19) | +6.07→ **+6.41 (1.77–10.84)** |
| H−O (count 1) | +1.36→ +0.83 (−1.22–2.51) | +2.25→ +1.85 (−0.04–3.65) | +0.93→ +0.95 (−1.58–2.98) |
| DH−DO (count 2) | −0.77→ −0.68 (−3.54–2.92) | +3.66→ +3.58 (−1.15–8.49) | +2.09→ +2.45 (−3.64–8.05) |
| DH−HO (count 2) | +6.81→ **+4.91 (2.46–7.59)** | +6.45→ **+6.11 (3.71–8.86)** | +7.64→ **+8.57 (5.87–11.44)** |
| DO−HO (count 2) | +7.58→ **+5.59 (3.29–7.79)** | +2.79→ +2.53 (−2.23–7.00) | +5.54→ **+6.12 (1.17–11.08)** |

（旧差值列由旧 cell 值相减核对；如 D−H NHANES 52.405−44.061 = 8.345。以 `_fixed.csv` 为准。）

### D4. 一致性互证（不依赖旧公式的三个独立口径）

| 口径 | NHANES none | NHIS none | 来源 |
|---|---|---|---|
| 饱和模型 g-computation（修正） | 9.29 | 16.08 | `v2r_std_cells_fixed.csv` |
| 冻结计数模型 std(CMM3=0) | 9.05 | 15.32 | `v2_q2_standardised_prevalence.csv`（脚本 24，不经 bug 公式） |
| 该 cell 观察加权患病率 | 8.1 | 12.9 | Table 4（`v2cells`/svymean） |
| NHIS composite：修正 none 24.70；全样本加权复合患病率 28.75% | — | — | 修正 CSV；稿件 3.5(b) |

三个口径不要求相等（模型不同、参照分布不同），但处于同一邻域，方向与量级自洽。**"OR 2.50 vs 标准化比值"的解释已写入稿件**：logistic 非可折叠 + 协变量分布不同 ⇒ 标准化比值 16.05/9.29 = 1.73 不应等于 OR 2.50；审查者按 OR 2.50 反算的 20.4% 是把 OR 当风险比的可折叠误用，稿件 3.4 与讨论给出正确口径（Table 4 观察值 25.5% 在含糖尿病人群中本身即高于 OR 弯折的粗算）。
   审稿结论：P0 三方矛盾（3.9 / 52.4 / 2.50）的根源 100% 归属实现错误，与模型或结论无关。

### D5. OOF 池化预测（Amendment D item b；Table 7/S3–S4 数据源）

- `v2q_oof_pred.csv`（逐个体 OOF 记录，5.9 MB）、`v2q_pooled_metrics.csv`（pooled weighted AUC/Brier + 校准斜率/截距及设计 SE）、`v2q_design_dauc.csv`（ΔAUC 点估计 + PSU-within-strata 乘数权重百分位 bootstrap 区间，300 重，作用于**修正冻结**的 OOF 预测——bootstrap 传播调查设计，不重拟合折，稿件注明；无外部验证声称）。
- **对账与再修复**：本 § 逐格核对 Table 7 时发现两处转录错误——Panel A 的 NHIS AMD Base 印为 0.773（实为 0.769）、NHANES AMD count 行印为 0.796（实为 0.794）；已于主稿同步更正，修复后各行与 Panel B 的 ΔAUC 完全自洽（NHIS AMD 0.773−0.769 = +0.0036 ✓；NHANES AMD 0.796−0.794 = −0.0019 ✓）。Panel B 12 格、校准区间文字（0.98–1.00 / 0.90–0.98；截距 −0.00 至 −0.03 / −0.07 至 −0.29）与 CSV 对账全部一致。
- Table 7 Panel B 的 "−0.0000" 系 −0.000031（NHANES cataract components−count ΔAUC 下界）按 4 位小数的如实舍入，予以保留。

### D6. 修正后数值口径（三方矛盾关闭）

审查者 P0 直接答复要点（已同步入 D4 表）：(a) bug 证实（5e-14 复现）；(b) 修正值 none 9.29 / D 16.05（NHANES）与 OR 2.50 逻辑自洽且与冻结计数模型 std(0)=9.05、观察基线 8.1 互证；(c) OR 反算 20.4% 的“矛盾”源自把 logistic OR 当可折叠风险比，属解释口径问题而非数值问题。

### D7. P1 follow-up 注册（Amendment D 第 7 条；本轮未运行）

(a) BPXSY1–4 官方规范审计（首读省略、仅有 BPXSY1 的参与者）；(b) 同一样本 SES 阶梯重拟合；(c) IPC 完成模型诊断与缺失机制讨论；(d) 多病指数引用补强（不得新增不可核实引用）。四项均不影响已报数值——数值修正后已复核。

### D8. 修订验收状态（12 项）

| # | 验收项 | 状态 | 证据 |
|---|---|---|---|
| 1 | P0：标准化患病率修复 + 三方矛盾核清 | ✅ | 脚本 30、`*_fixed.csv`、bug 证据、§九 D1–D4 |
| 2 | Table 脚注删 `F = χ²/q = 0.947` | ✅ | 主稿 3.2 表注 |
| 3 | NHANES AMD `(206)` 标注为事件数 | ✅ | 主稿 3.5(d)/Table 8 注 |
| 4 | NHIS 年龄层写 `45–59` | ✅ | 主稿 3.5(e) |
| 5 | CRP 中介纯描述性（删 causal claim） | ✅ | 主稿 2.4 |
| 6 | 2.1 改 "internal methodological review" | ✅ | 主稿 2.1 |
| 7 | 血脂删 "fasting lipid panel"；CRP serum/hs-CRP | ✅ | 主稿 2.2/2.4 |
| 8 | NHIS 复合改名 + 不称客观患病率/新发 | ✅ | 主稿 2.3/3.5(b)/S 部 |
| 9 | 交互项与不显著检验措辞规范化 | ✅ | 主稿 2.6/3.2 |
| 10 | 同计数直接 OR-ratio（Table 5）+ 绝对差 | ✅ | `v2r_within_count_contrasts.csv`、`_diffs_fixed` |
| 11 | OOF 池化预测（含 ΔAUC 设计感知） | ✅（含 Table 7 两处转录修复） | 脚本 31、`v2q_*`、§九 D5 |
| 12 | 流程件：Cover Letter / Amendment D / 审计 §九 / 全稿 sweep | ✅ | `Cover_Letter_v2.md`、计划文件、本 § |

**未完成（承接 §C8，非数值阻塞）**：STROBE 逐条核对；Fig 1–3 绘制（Fig 2 需用 `_fixed` CI 重绘）；`github_repo` 打包 v1.0.7（应收纳脚本 30/31、`v2r_*_fixed`/`v2q_*`、计划 Amendment D——如按语义可顺延 tags 至 v1.0.8）；期刊匹配与落款。P1 队列见 D7。

## 十、Q1 投稿前修订（BJO 目标）：1,000 次 bootstrap、重定位与验收（2026-11-20）

**触发。** 外部 Q1 级投稿前审读（目标 British Journal of Ophthalmology）提出五项优先修改：① 以"数量 vs 组成异质性"重定位，并把事后分析明确为 hypothesis-generating；② 主 bootstrap 由 300 升至 ≥1,000，报告失败次数与区间稳定性；③ 明确两库为跨测量体系的三角验证而非严格复刻；④ 说明多重比较、每 cell 事件数与设计自由度；⑤ 将 CRP、AMD、预测降为次要。本轮全部执行，并登记为计划 Amendment E（运行后 append）。

### E1. Bootstrap 升档与稳定性（脚本 32/33）

| 面板 | 数量 | 重复次数 | 失败 | 前 300 次复现存档 | 宽度比（1,000/300） | SD 比 | 显著性判断一致 | 最大端点移动 |
|---|---|---|---|---|---|---|---|---|
| 标准化 cell + 组内差 | 42 | 1,000 | 0 | 0（精确） | 0.947–1.138 | 0.955–1.077 | 42/42 | 0.64 pp |
| 设计感知 ΔAUC | 16 | 1,000 | 0 | 2.0 × 10⁻¹⁶ | 0.956–1.062 | 0.954–1.043 | 16/16 | < 0.001 AUC |

- 机制：同 seed、同逐次抽样流 ⇒ 1,000 次运行的前 300 次与存档 300 次**逐位相同**，故稳定性对照是精确对照而非重跑。
- 结论：1,000 次区间取代 Table 7 Panel B、S8、3.4、3.5(b)、摘要与 Fig 2 图注中的 300 次区间；**所有点估计不变**，无任何显著性判断翻转。
- 证据：`v2t_run_log_std1000.txt`、`v2t_run_log_dauc1000.txt`、`v2t_std_cells_1000.csv`、`v2t_std_diffs_1000.csv`、`v2t_boot_stability.csv`、`v2t_dauc_1000.csv`、`v2t_dauc_stability.csv`。

### E2. 稿件重定位与文本改动

1. **标题**改为 "Cardiometabolic Multimorbidity Composition and History of Cataract Surgery: A Cross-Sectional Analysis of Two Nationally Representative US Surveys"。
2. **摘要**改为 BJO 结构化（Background/aims、Methods、Results、Conclusions），压缩为四项核心信息，明确"post hoc / hypothesis-generating"。
3. **Introduction** 以"count 是可检验的约束"立论，补疾病聚集与眼科结局缺口；CRP 动机降为一句。
4. **Discussion** 以组成异质性开篇；新增"三角验证而非复刻"段；把关联与预测明确拆开；CRP/AMD 压缩为一段边界说明；结论改为 hypothesis-generating。
5. **章节标题**统一用 "post hoc exploratory"；2.1 三层溯源段保留拒稿历史原文。
6. **方法透明**：2.1 三角验证声明；2.2 自报 BMI 错分 caveat；2.6 设计 df（PSU−strata）与残差 df、1,000 次失败计数与稳定性、四对比 Holm 家族。
7. **结果加固**：Table 4 增加每 cell 事件数（NHANES/ NHIS）；Table 5 后补 Holm 结论；3.6/3.7 精简。
8. **可及性**：Data/Code availability 给出公开仓库 URL 与 v1.0.7；脚本范围更新为 01–33，Amendments A–E。
9. **补充材料**：新增 `Supplementary_Tables_S8_S9_2026-11-20.md`（S8a cells、S8b diffs、S8c 300-vs-1000 稳定性、S9 全对比 + Holm）。

### E3. Q1 修订验收（12 项）

| # | 验收项 | 状态 | 证据 |
|---|---|---|---|
| 1 | 研究问题重定位（标题/摘要/引言） | ✅ | 主稿标题、Abstract、§1 |
| 2 | 事后分析定位 hypothesis-generating | ✅ | 摘要 Conclusions、§2.1 Tier 3、§4 |
| 3 | Bootstrap ≥1,000 + 失败计数 + 稳定性 | ✅ | 脚本 32/33、E1 表、S8c |
| 4 | 多重比较家族 + Holm | ✅ | §2.6、§3.3、S9 |
| 5 | 每 cell n/事件/加权比例/稳定性 | ✅ | Table 4（n (events)）、S8a |
| 6 | 复杂抽样 df/PSU/strata 说明 | ✅ | §2.6 |
| 7 | 跨库测量差异与三角验证 | ✅ | §2.1/2.2/§4 |
| 8 | 手术史结局措辞统一（非 incidence/risk） | ✅ | 标题/摘要/§4 sweep |
| 9 | 预测分析降级 | ✅ | 摘要单句、§3.6/§4 |
| 10 | CRP/AMD 精简 | ✅ | §2.4/§3.7/§4 |
| 11 | 数据/代码可及性（URL） | ✅（v1.0.7 push 见 E4） | Declarations |
| 12 | 参考文献更新 | ⚠️ 部分 | 未新增不可核实引用；投稿前需 2–3 篇近五年 verified |

### E4. 投稿前剩余项

1. **仓库 v1.0.7**：收纳脚本 22–33、`v2*`/`v2r*`/`v2t*` 输出、计划 Amendments A–E、审计 §九/§十、S8/S9 补充表；commit + tag + push（本轮尝试，若认证失败则保留本地 tag 并记录）。
2. **Fig 1–3 重绘**：Fig 2 用 1,000 次 CI；Fig 3 与新 Table 5 对齐。
3. **STROBE 逐条核对**：现有 checklist 为旧版，需按重定位后的稿件逐条更新页码/条目。
4. **参考文献**：补 2–3 篇近五年、PubMed 可核实的多病组成/眼科流行病学文献；不引入不可核实条目。
5. **BJO 格式**：摘要词数、标题页、伦理声明、图件规格按 BJO 指南最终核对；Cover Letter 已改为 BJO 版本。