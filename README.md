# DNTR · AI-TOD 평가 실행 도구

[DNTR](https://github.com/hoiliu-0801/DNTR)을 기반으로 작은 객체 검출 실험을 반복하는 저장소입니다. [run.sh](mmdet-dntr/run.sh)에서 같은 설정으로 10장 점검, 부분 평가, 전체 평가를 선택할 수 있습니다.

[실험 보고서 모음](https://github.com/skku970412/dntr_doligo_new) · [검출기 설정](mmdet-dntr/configs/aitod-dntr/aitod_DNTR_mask.py) · [평가 코드](mmdet-dntr/tools/test.py)

## 준비할 파일

| 항목 | 기본 경로 또는 기준 |
| --- | --- |
| 가상환경 | 저장소 **상위 폴더**의 `venv/bin/activate`를 사용합니다. |
| 평가 이미지와 주석 | `mmdet-dntr/data/aitod/`에 배치합니다. `subset` 모드는 `annotations/aitod_test_v1_1.0.json`에서 앞쪽 표본을 추출합니다. |
| 체크포인트 | `mmdet-dntr/work_dirs/aitod_DNTR_mask/AI-TODv1_map_27.2.pth` |
| LRP 평가 | [cocoapi-aitod](https://github.com/jwwangchn/cocoapi-aitod)와 환경 호환성을 확인합니다. LRP를 생략할 때는 `--no-lrp`를 사용합니다. |

## 평가 순서

저장소 루트에서 [MMDetection 환경](mmdet-dntr/README.md)을 준비하고 데이터와 가중치 경로를 확인하세요. 처음에는 부분 평가로 표본을 직접 생성해 볼 수 있습니다.

```sh
cd mmdet-dntr
bash run.sh subset --limit 10 --tag check
bash run.sh subset --limit 50 --tag final50
bash run.sh full --tag full_eval
```

`smoke` 모드는 10장용 주석 파일이 이미 있을 때 사용합니다. 각 실행은 `logs/` 아래에 시간과 태그가 붙은 디렉터리를 만들고 `run.log`와 `results.pkl`을 저장합니다.

## 원 논문의 비교 자료

아래 표는 [DNTR 원본 구현](https://github.com/hoiliu-0801/DNTR)에 수록된 수치입니다. 이 저장소에서 실행한 평가와 구분해 보세요.

<details>
<summary>AI-TOD와 VisDrone의 원 논문 성능표</summary>

Table 1. **Training Set:** AI-TOD trainval set, **Testing Set:** AI-TOD test set, 36 epochs, where FRCN, DR denotes Faster R-CNN and DetectoRS, respectively.

|Method | Backbone | mAP | AP<sub>50</sub> | AP<sub>75</sub> |AP<sub>vt</sub> | AP<sub>t</sub>  | AP<sub>s</sub>  | AP<sub>m</sub> |
|:---:|:---:|:---:|:---:|:---:|:---:|:---: |:---: |:---: |
FRCN | R-50 | 11.1 | 26.3 | 7.6 | 0.0 | 7.2 | 23.3 | 33.6 | 
ATSS | R-50 | 12.8 | 30.6 | 8.5 | 1.9 | 11.6 | 19.5 | 29.2 | 
ATSS w/ DN-FPN | R-50 | 17.9 | 41.0 | 12.9 | 3.7 | 16.4 | 25.3 | 35.0 |
NWD-RKA | R-50 | 23.4 | 53.5 | 16.8 | 8.7 | 23.8 | 28.5 | 36.0 |
DNTR | R-50 | 26.2 | **56.7** | 20.2 | 12.8 | 26.4 | 31.0 | 37.0 | 
DNTR (New) | R-50 | **27.2** | 56.3 | **21.8** | **15.2** | **27.4** | **31.9** | **38.5** |

Table 2.  **Training Set:** Visdrone train set, **Validation Set:** Visdrone val set, 12 epochs,

|Method | Backbone |AP| AP<sub>50</sub> | AP<sub>75</sub> |
|:---:|:---:|:---:|:---:|:---:|
DNTR | R-50 | 34.4 | 57.9 | 35.3 |
UFPMP w/o DN-FPN| R-50 | 36.6 | 62.4 | 36.7 |
UFPMP w/ DN-FPN | R-50 | **37.8** | **62.7** | **38.6** |

</details>

[논문](https://arxiv.org/abs/2406.05755) · [모델 구조 PDF](dnfpn_v2.pdf) · [데이터 안내](https://drive.google.com/drive/folders/1CowS5BrujefWQxxlmOFfUuLOfUUm8w6U?usp=sharing) · [사전 학습 가중치](https://drive.google.com/drive/folders/1i0mYPQ3Cz_k4iAIvSwecwpWMX_wivxzY)

<details>
<summary>DNTR 및 DQ-DETR 인용 정보</summary>

```bibtex
@ARTICLE{10518058,
  author={Liu, Hou-I and Tseng, Yu-Wen and Chang, Kai-Cheng and Wang, Pin-Jyun and Shuai, Hong-Han and Cheng, Wen-Huang},
  journal={IEEE Transactions on Geoscience and Remote Sensing}, 
  title={A DeNoising FPN With Transformer R-CNN for Tiny Object Detection}, 
  year={2024},
  volume={62},
  number={},
  pages={1-15},
}

@InProceedings{huang2024dq,
author={Huang, Yi-Xin and Liu, Hou-I and Shuai, Hong-Han and Cheng, Wen-Huang},
title={DQ-DETR: DETR with Dynamic Query for Tiny Object Detection},
booktitle={European Conference on Computer Vision},
pages={290--305},
year={2025},
organization={Springer}
}
```

</details>
