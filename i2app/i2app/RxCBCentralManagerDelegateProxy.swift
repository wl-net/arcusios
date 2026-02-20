//
//  RxCBCentralManagerDelegateProxy.swift
//  i2app
//
//  Created by Arcus Team on 6/25/18.
/*
 * Copyright 2019 Arcus Project
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *   http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */
//

import CoreBluetooth
import RxSwift
import RxCocoa

public class RxCBCentralManagerDelegateProxy
  : DelegateProxy<CBCentralManager, CBCentralManagerDelegate>
  , DelegateProxyType
  , CBCentralManagerDelegate {

  public weak private(set) var central: CBCentralManager?

  internal var stateBehaviorSubject: BehaviorSubject<CBManagerState>!

  // MARK: - Initialization

  public init(centralManager: CBCentralManager) {
    self.central = centralManager
    self.stateBehaviorSubject = BehaviorSubject<CBManagerState>(value: centralManager.state)
    super.init(parentObject: centralManager, delegateProxy: RxCBCentralManagerDelegateProxy.self)
  }

  deinit {
    stateBehaviorSubject.onCompleted()
  }

  // MARK: - DelegateProxyType

  public static func registerKnownImplementations() {
    self.register { RxCBCentralManagerDelegateProxy(centralManager: $0) }
  }

  public static func currentDelegate(for object: CBCentralManager) -> CBCentralManagerDelegate? {
    return object.delegate
  }

  public static func setCurrentDelegate(_ delegate: CBCentralManagerDelegate?, to object: CBCentralManager) {
    object.delegate = delegate
  }

  // MARK: - CBCentralManagerDelegate

  public func centralManagerDidUpdateState(_ central: CBCentralManager) {
    self.stateBehaviorSubject?.onNext(central.state)
    self._forwardToDelegate?.centralManagerDidUpdateState(central)
  }
}
